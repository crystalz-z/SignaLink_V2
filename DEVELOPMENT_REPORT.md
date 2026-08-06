# SignaLink: MediaPipe Landmark Pipeline — Development Report

This report documents the migration of SignaLink's ASL recognition pipeline
from a CNN/image classifier to a MediaPipe hand-landmark classifier, and
the surrounding feature, tooling, and diagnostic work carried out to reach
a confirmed-working state on Android.

---

## 1. Starting State and Objective

SignaLink's existing recognition pipeline (`tflite_service.dart` +
`frame_inference_isolate.dart`) is a MobileNetV2 transfer-learning image
classifier: raw camera frames are center-cropped, resized to 224×224, and
classified directly by a CNN into 29 classes (A–Z, del, space, nothing).
Two quantized exports exist (`signalink_model_fp16.tflite`,
`signalink_model_int8.tflite`), trained via `ai_model/training/train_model.py`
and `quick_retrain.py` on the Kaggle "ASL Alphabet" dataset (grassknoted,
~87,000 studio-clean images), with a held-out real-world test set (Dan
Rasband's "ASL Alphabet Test") used for honest evaluation.

Measured accuracy (`ai_model/models/benchmark_results.json`, n=870
real-world test samples):

| Variant | Real-world accuracy | Avg. latency | Model size |
|---|---|---|---|
| FP16 | 28.7% | 15.6 ms | 4.7 MB |
| INT8 | 27.5% | 16.5 ms | 2.8 MB |

Training-time validation accuracy was reported separately (as ~88%) —
the large gap between validation and real-world accuracy is the
generalization problem this project set out to address: a studio-clean
training distribution does not transfer to live, uncontrolled camera
conditions.

**Objective**: replace the pixel-classification approach with a
landmark-based pipeline — MediaPipe hand-landmark detection feeding a
small classifier trained on the 21-point (x, y, z) landmark geometry
rather than raw pixels — hypothesized to generalize better across
lighting, background, and skin tone than a CNN trained on a narrow
studio-image distribution. This requires: (1) an on-device landmark
detector, (2) a small classifier (`landmark_model.tflite`, already
trained separately and provided as an artifact — see §2), and (3)
integrating both into the existing Flutter app alongside the CNN
pipeline, since the landmark detector chosen is Android-only and Windows
must keep working.

---

## 2. Hand-Landmark Package Evaluation

Four distinct packages/approaches were evaluated for on-device hand
landmark extraction, in the following order:

### 2.1 `google_mlkit_hands` — does not exist

The initial integration request specified `google_mlkit_hands`. Verified
against pub.dev and Google ML Kit's actual package family
(`google_mlkit_barcode_scanning`, `_face_detection`, `_face_mesh_detection`,
`_pose_detection`, `_image_labeling`, `_object_detection`,
`_digital_ink_recognition`, etc.) that **no such package exists** — ML Kit
has no hand-landmark API at all. Hand landmarks are a MediaPipe Tasks
capability, not an ML Kit one. This was caught before any implementation
work began.

### 2.2 `hand_landmarker` (JNI bridge to Google's MediaPipe Tasks) — chosen, version-conflicted, then reverted

Selected as the real package for this capability: a JNI-bridged plugin
wrapping `com.google.mediapipe.tasks.vision.handlandmarker.HandLandmarker`
(Google's native MediaPipe Tasks library), Android-only.

- Initial integration was written against v3.0.1's assumed API (a
  stream-based `processFrame()`/`landmarkStream` design, by analogy with
  similar plugins).
- v3.0.1 requires `camera: ^0.12.0+1`, which conflicts with this project's
  vendored `camera_windows_patched` fork (pinned to `camera: ^0.11.2` — see
  §4/§6). Downgraded to **v2.2.0**, whose actual API is materially
  different: a **synchronous** `HandLandmarkerPlugin.detect(CameraImage,
  int sensorOrientation) -> List<Hand>` call (no stream), with `Hand`
  already running detection in a background isolate. `mediapipe_service.dart`
  was rewritten against the real v2.2.0 source (read directly from the pub
  cache, not trusted from documentation) rather than the v3.0.1 assumption.
- Later, evaluating whether v3.0.1 would resolve a rotation bug (§5) found
  it does not, and additionally removes the synchronous `detect()` method
  entirely in favor of `LIVE_STREAM` mode + `detectAsync()` callbacks — a
  larger API rewrite for no benefit. v2.2.0 remained the version used,
  ultimately vendored and patched (§5).

### 2.3 `hand_detection` + `opencv_dart`/`dartcv4` — attempted as an x86_64-capable alternative, abandoned

`hand_landmarker`'s underlying native AAR
(`com.google.mediapipe:tasks-vision`) ships `arm64-v8a`/`armeabi-v7a`
native libraries only (confirmed by inspecting the Gradle transform cache
directly) — no `x86_64` build. Combined with the Android Emulator's QEMU2
refusing to run `arm64-v8a` system images on an x86_64 host at all
(§3), this meant MediaPipe testing had no available emulator path on this
Windows/x86_64 development machine.

`hand_detection` was evaluated as an alternative: a reimplementation of
MediaPipe's palm-detection + hand-landmark pipeline on raw TFLite models
(via `flutter_litert`), rather than Google's Tasks Vision AAR — its CPU
(XNNPACK) inference path is architecture-portable, so it would run on the
x86_64 emulator. Its actual API (`HandDetector.create()`/
`detectFromCameraImage()`, pixel-space landmark coordinates requiring
division by image width/height before wrist-relative normalization) was
read directly from its pub cache source and integrated.

**Abandoned**: `hand_detection`'s OpenCV dependency chain
(`opencv_dart` → `dartcv4`) uses Dart's native-assets build-hook mechanism
(CMake+NDK source compilation at build time, not a conventional Gradle
plugin) rather than a prebuilt native library. This build hook has a
Windows path-quoting bug — it fails on any Windows username containing a
space (`'C:\Users\Khwa' is not recognized...`), which this development
machine's username triggers unconditionally. No workaround exists short of
patching the hook itself. Reverted `pubspec.yaml` and
`mediapipe_service.dart` back to the `hand_landmarker` 2.2.0 version.

### 2.4 Resolution: physical device testing

Rather than continue pursuing emulator compatibility, testing moved to
physical Android hardware connected via USB (a Samsung Galaxy Tab A7 Lite,
later a Samsung Galaxy A04s/SM-A047F for budget-hardware performance
testing) — sidestepping the emulator/architecture problem entirely, and
matching Google's own recommended testing approach for MediaPipe Tasks.

---

## 3. Environment and Tooling Issues

Several environment-level issues were encountered and resolved during
this work, independent of the application code itself:

- **Android system image acquisition**: the Android SDK Manager's normal
  download path for an `arm64-v8a` system image was unreliable (reported
  as a corrupted/failed download); worked around by installing the system
  image manually.
- **QEMU2 ARM64/x86_64 hard incompatibility**: an `arm64-v8a` AVD launched
  via Android Studio failed silently after a multi-minute "starting up"
  hang, with no error surfaced in the GUI. Running the emulator directly
  from the command line (`emulator -avd <name> -verbose`) surfaced the
  real, immediate cause: `FATAL | Avd's CPU Architecture 'arm64' is not
  supported by the QEMU2 emulator on x86_64 host. System image must match
  the host architecture.` This is a hard, version-independent limitation
  (confirmed it is not fixable by RAM/heap tuning, API level, or Windows
  Hypervisor Platform configuration) — resolved by testing on physical
  hardware instead (§2.4).
- **Stale `flutter.bat.lock`**: the Flutter SDK's own bootstrap script
  acquires a lock file (`<flutter-sdk>/bin/cache/flutter.bat.lock`) on
  startup. Repeated forced termination of `flutter`-spawned processes
  during earlier troubleshooting (chasing what was initially misdiagnosed
  as pub-cache lock contention) left this lock in a stale state, causing
  every subsequent `flutter` invocation — including plain `flutter
  --version` — to hang indefinitely waiting on a lock nothing would ever
  release. Diagnosed by finding the lock file directly in the SDK cache
  directory; resolved by deleting it. (`dart pub get`, which bypasses the
  `flutter` wrapper script entirely, was unaffected throughout and served
  as a useful differential diagnostic.)
- **Residual intermittent slowness / antivirus scanning**: even after
  clearing the stale lock, `flutter` invocations remained intermittently
  slow or unresponsive (some completed in seconds, others hung for
  minutes with no clear pattern). Resolved by adding Windows Defender
  exclusions for the Flutter SDK directory, the pub cache
  (`%LOCALAPPDATA%\Pub\Cache`), and the project folder, and disabling
  Flutter analytics (`flutter config --no-analytics`) — confirmed
  afterward that `flutter --version` and subsequent commands ran
  consistently in about a second.
- **`dartcv4` native-assets build-hook path-quoting bug** (Windows
  usernames containing spaces): see §2.3.

Two items were reported as part of this project's troubleshooting history
that this report cannot independently verify from the session record:
an NDK corruption issue, and a Program Files vs. custom Flutter SDK PATH
conflict. NDK versions 27.0.12077973 and 28.2.13676358 were confirmed
present and correctly installed when checked during the `dartcv4`
investigation, with no corruption observed at that point. These two items
should be filled in from direct notes/memory if they are to be included
in a dissertation methodology chapter, rather than sourced from this
report.

---

## 4. Feature and UI Work

Completed alongside the pipeline migration:

- **Layout overflow fixes**: `recognition_screen.dart`'s body Column
  restructured into two flex-bounded regions (camera preview,
  scrollable content below) so accumulated card content can never
  overflow the screen regardless of what's visible at once. A second pass
  added responsive sizing (`MediaQuery`-driven `isCompact` threshold at
  400 logical px) for card padding, the predicted-letter icon box, and the
  lock indicator, targeting ~360–400dp-class devices (e.g. 720px-wide
  HD+ phones) after testing surfaced cramping/overflow on a Samsung
  Galaxy A04s.
- **Current Word display**: new `currentWordProvider`
  (`current_word_provider.dart`) tracking the word being spelled
  letter-by-letter via the existing sustained-confidence capture gate.
  "del" and "space" predictions — previously excluded from the capture
  gate entirely — now qualify and edit the word (delete last character /
  append space) instead of being added to the captured-frame thumbnail
  gallery. A card UI shows the live text with Save-to-History and Clear
  actions.
- **Local persistence via Hive**: prior to this work, all state
  (history, settings, theme, captured frames) was in-memory only. Added
  `hive_ce`/`hive_ce_flutter` (the actively-maintained community
  continuation of the original `hive`/`hive_flutter`, which has not
  published a stable release in approximately five years) for: History
  (finished/saved words), Settings (camera quality, sensitivity), theme
  mode, and a new low-level `letterCaptureLogProvider` recording every
  individual capture-gate lock-in (letter, confidence, timestamp) —
  distinct from History (explicitly saved words) and from the in-memory
  visual thumbnail gallery (session-only by design, since persisting
  JPEG thumbnails indefinitely was judged not worth the storage cost).
  Pure-Dart, no platform channels, confirmed to work identically on
  Android and Windows.
- **Learn Signs screen**: switched its label source from the CNN
  pipeline's `class_indices.json` (29 classes, includes "nothing") to
  `landmark_labels.json` (28 classes, matching the pipeline actually
  running), so the reference grid matches the live model's class set
  exactly. Filename convention: `A.png`…`Z.png`, `del.png`, `space.png`.
- **Settings audit and wiring**: audited every setting shown in the UI
  against whether it actually affected behavior. Findings: Sensitivity
  was already fully live (confirmed the confidence threshold is read
  directly in the capture gate every frame); Dark Mode was already live;
  Camera Quality was UI-only (the camera controller ignored it, hardcoded
  to `ResolutionPreset.low`) — wired to actually control camera
  resolution; Offline Mode was a non-interactive, permanently-disabled
  switch describing a fact (both pipelines are always on-device) rather
  than a real setting — converted to static text; Preferred Sign Language
  had a setter that was never called from any UI (a static "ASL" pill) —
  left as-is, since there is no second (BSL) model to switch to.
- **Budget-hardware performance tuning**: on the Galaxy A04s
  (Exynos 850, 3–4 GB RAM), inference throttle increased from 250ms to
  600ms, and the default Camera Quality setting lowered from HD to SD
  (`ResolutionPreset.low`) for new installs (existing persisted user
  preferences are unaffected).
- **Missing captured-frame thumbnails, fixed**: the MediaPipe pipeline's
  captured-frame gallery was showing blank (black) thumbnails. Root
  cause: `RecognitionRouter` supplied a zeroed placeholder buffer for
  every processed frame, since MediaPipe detection (unlike the CNN
  pipeline's own preprocessing) produces no cropped RGB image as a
  byproduct, and building one on every throttled frame would be wasted
  work for the ~5-in-6 frames never actually kept. Fixed by exposing a
  reusable `cameraFrameToCroppedRgb()` conversion (factored out of the
  CNN pipeline's existing crop/resize logic in
  `frame_inference_isolate.dart`) and having `RecognitionRouter` build a
  real thumbnail lazily, via `compute()`, only at the moment a capture
  actually locks in.
- **Debug landmark visualization overlay**: a `CustomPainter`
  (`_LandmarkPainter` in `recognition_screen.dart`) drawing the 21
  detected landmark points and the standard MediaPipe hand-skeleton
  connections over the live camera preview, positioned inside the same
  `FittedBox`/`SizedBox` transform the preview itself uses (so it scales
  identically without reimplementing the cover-fit math). Originally
  built as a general debugging aid; became the direct means of confirming
  the rotation bug in §5.

**Not implemented in this session**: a front/back camera toggle was
requested (swipe gesture or corner icon button, defaulting to back
camera, proper controller disposal, parity across both pipelines) but
work was explicitly deferred in favor of the rotation bug investigation,
which was identified as the higher-priority functional blocker, and was
not returned to afterward. This remains outstanding.

---

## 5. Root-Cause Diagnosis and Fix: Landmark Rotation Bug

### Symptom

Landmark predictions were confidently but consistently wrong — not
noisy/random, but systematically mismatched to the actual sign being
made. Direct visual confirmation via the debug landmark overlay (§4)
showed the detected landmark skeleton rotated as if in landscape
orientation while the hand was held in portrait, matching the camera
preview.

### Investigation

A structured, ranked diagnostic pass was carried out first, covering:
wrist-relative normalization consistency between the live app and the
stated training-time normalization (confirmed to match exactly — plain
subtraction of the wrist landmark's x/y/z, no scaling); the 63-feature
ordering (confirmed to follow MediaPipe's standard 21-point index order);
the label→index mapping in `landmark_labels.json` (independently
confirmed correct — the training script was later confirmed by the
project owner to build this file from the same dictionary used to encode
training labels); z-coordinate scale (logged live values for review,
found to be of a plausible order of magnitude, not wildly divergent); and
camera resolution/aspect ratio versus training images (deprioritized,
since MediaPipe's own palm-detection crop-to-square step should largely
absorb source aspect-ratio differences).

Camera rotation-direction convention was checked explicitly, since
Android's `sensorOrientation` and MediaPipe's
`ImageProcessingOptions.setRotationDegrees()` could plausibly use opposite
(clockwise vs. counterclockwise) sign conventions. Verified directly
against Google's published API documentation: both are documented as
**clockwise** — this hypothesis was ruled out.

### Root cause

Traced the full pipeline end-to-end: `recognition_screen.dart` sets
`sensorOrientation` once from `CameraDescription.sensorOrientation`
(confirmed 90 via device logs); `recognition_router.dart` and
`mediapipe_service.dart` pass this value through unchanged, every frame,
down to the native plugin call — no bug in any Dart-layer value.

The actual defect is in `hand_landmarker`'s native Kotlin implementation
(`MyHandLandmarker.kt`, `detectFromYuv()`): the camera frame is decoded
into a `Bitmap` at its raw, unrotated sensor dimensions, and the
`sensorOrientation` value is passed **only** as metadata to
`ImageProcessingOptions.setRotationDegrees()` — the bitmap's pixels and
dimensions are never physically rotated or swapped anywhere in the code.

This was confirmed as the actual defect (rather than a theoretical
concern) by direct comparison against Google's own official Android
reference implementation for this exact use case
(`HandLandmarkerHelper.kt`, from `google-ai-edge/mediapipe-samples`),
fetched and read directly from GitHub. Google's own sample **never uses
`ImageProcessingOptions.setRotationDegrees()`** for this purpose — it
always physically pre-rotates the decoded bitmap via
`Matrix().postRotate(rotationDegrees)` + `Bitmap.createBitmap(...,
matrix, true)` before ever constructing the `MPImage` passed to
MediaPipe. The CNN pipeline in this same project already follows the
equivalent correct pattern (`frame_inference_isolate.dart`'s
`img.copyRotate()`, called before any further processing) — `MyHandLandmarker.kt`
was the outlier.

`hand_landmarker` 3.0.1's source was checked directly (not just its
changelog) as a potentially cheaper fix than vendoring a patch: its YUV
decoding path was rewritten (direct YUV→ARGB conversion replacing a
YUV→NV21→JPEG→Bitmap round trip), but the rotation handling is
**unchanged** — it still relies solely on
`ImageProcessingOptions.setRotationDegrees()`. Upgrading would not have
fixed the bug, and would have added its own cost (removal of the
synchronous `detect()` API in favor of `LIVE_STREAM`/`detectAsync()`, and
the `camera` version conflict noted in §2.2). Ruled out as a path.

### Fix

Vendored a minimally-patched fork of `hand_landmarker` 2.2.0 into
`flutter_app/third_party/hand_landmarker_patched/`, following the same
vendoring convention already established in this project for
`camera_windows_patched` (only `pubspec.yaml`, `lib/`, and `android/` —
including the bundled `hand_landmarker.task` model asset — are kept;
`test/`, `example/`, and dev-only tooling config are dropped).

The only code change is in `MyHandLandmarker.kt`'s `detectFromYuv()`:
the decoded bitmap is now physically rotated via `Matrix`/
`Bitmap.createBitmap(..., matrix, true)` before constructing the
`MPImage`, mirroring Google's reference pattern exactly, and
`ImageProcessingOptions.setRotationDegrees()` is no longer called (there
is nothing left to rotate once the bitmap itself is upright). No other
part of the plugin was modified. `pubspec.yaml` now references the
vendored copy via a path dependency instead of the pub.dev-hosted
version.

### Verification

`flutter analyze`: no issues. Deployed via `flutter run` to the Samsung
Galaxy A04s: build, install, and launch succeeded cleanly, with no errors
attributable to the vendored plugin (Kotlin compilation, Gradle
resolution, or the bundled model asset). Visual confirmation via the
debug landmark overlay, and subsequent testing across all 28 classes,
confirmed correct landmark alignment with actual hand position — the
recognition pipeline is now confirmed working end-to-end.

---

## 6. Final Architecture

### Platform routing

`recognition_router.dart` selects the active pipeline at runtime:

- **Android**: MediaPipe hand-landmark detection
  (`mediapipe_service.dart`, via the vendored, rotation-patched
  `hand_landmarker`) feeds a small landmark classifier
  (`landmark_tflite_service.dart`, `landmark_model.tflite` / 28 classes:
  A–Z, del, space). MediaPipe detecting no hand at all is itself the
  "nothing" signal for this pipeline (the landmark classifier has no
  explicit "nothing" class).
- **iOS/Windows**: the original CNN pipeline
  (`tflite_service.dart` + `frame_inference_isolate.dart`,
  `signalink_model_*.tflite` / 29 classes including "nothing"),
  unchanged. Windows camera frames arrive via the vendored
  `camera_windows_patched` fork's `FrameAvailabledEvent` stream (raw
  RGBA), since the official `camera_windows` plugin has no live
  frame-streaming support.

Both pipelines are exposed through the same interface
(`RecognitionRouter.processFrame()`/`processRgba()` returning a common
`FrameRecognition`), so `recognition_screen.dart`'s capture gate,
persistence hooks, and UI are entirely pipeline-agnostic.

### Key file structure (`flutter_app/`)

```
lib/
  services/
    mediapipe_service.dart          # MediaPipe landmark extraction (Android)
    landmark_tflite_service.dart    # Landmark classifier (28 classes)
    tflite_service.dart             # CNN classifier (29 classes, iOS/Windows)
    frame_inference_isolate.dart    # CNN preprocessing/inference isolate;
                                     #   also the shared cameraFrameToCroppedRgb()
    recognition_router.dart         # Platform-routes between the two pipelines
    recognition_service.dart        # CNN pipeline's service wrapper
  providers/                        # Riverpod state — recognition, settings,
                                     #   theme, history, current word,
                                     #   letter-capture log, captured frames
  models/                           # HistoryEntry, LetterCapture, CapturedFrame,
                                     #   settings enums
  screens/recognition/recognition_screen.dart  # Capture gate, Current Word UI,
                                     #   debug landmark overlay (_LandmarkPainter)
  screens/learn_signs/learn_signs_screen.dart  # Reference grid, landmark_labels.json
  screens/settings/settings_screen.dart
  main.dart                         # Hive box bootstrap

third_party/
  camera_windows_patched/           # Vendored camera_windows fork (live
                                     #   frame streaming + error-surfacing patch)
  hand_landmarker_patched/          # Vendored hand_landmarker 2.2.0
                                     #   (bitmap-rotation patch — see §5)

assets/model/
  landmark_model.tflite, landmark_labels.json     # Landmark classifier (Android)
  signalink_model_fp16.tflite, signalink_model_int8.tflite,
  class_indices.json                              # CNN classifier (iOS/Windows)

ai_model/
  training/          # CNN training/conversion/benchmarking scripts (Python)
  models/             # benchmark_results.json and other CNN training outputs
```

Note: no Python training/extraction script for the landmark classifier
(`landmark_model.tflite`) exists in this repository — it was trained
externally and only the compiled model + label file were brought in as
assets. This was confirmed by exhaustive search during the diagnostic
pass in §5.
