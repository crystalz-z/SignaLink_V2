# SignaLink — Project State Handoff
**Purpose:** Full context dump to resume work in a new Claude chat (coding session) after switching accounts. Upload this file first in any new chat before continuing.

**Deadline:** August 7, 2026
**Current date/time of this handoff:** August 6, 2026, ~10 AM

---

## 1. Project Summary

SignaLink is a Flutter-based ASL alphabet recognition app (CET300 Final Year Project). Cross-platform: **Android (primary)** using a MediaPipe landmark pipeline, **Windows (secondary)** using an existing TFLite CNN pipeline. Offline, on-device only.

---

## 2. What's DONE (stable, won't change)

### CNN Pipeline (Windows path) — MODEL trained, APP CURRENTLY BROKEN
- MobileNetV2, trained on `grassknoted/asl-alphabet` (87k images, 1 signer)
- Results: 88.32% validation accuracy, ~30-35% real-world accuracy
- Root cause of the gap: verified in literature that this dataset has sign-accuracy errors (e.g. "T" is signed incorrectly)
- Exported as `signalink_model_int8.tflite` / `signalink_model_fp16.tflite`, integrated via `tflite_service.dart` + `frame_inference_isolate.dart`
- **⚠️ UPDATE (as of this handoff): the Windows build's camera fails to load** — this was previously assumed to be the safe, guaranteed-working fallback platform, but that is NO LONGER CONFIRMED. Exact error not yet captured — needs diagnosis in the next coding session before relying on Windows as a fallback demo path. Likely candidates given the existing architecture: an issue in the patched `camera_windows` fork (see pubspec.yaml comment — it's a community fork with a custom patch for `FrameAvailabledEvent`/live frame streaming, which the official plugin doesn't support), a regression introduced by recent dependency changes (hand_detection/opencv_dart/flutter_litert additions to pubspec.yaml may have altered dependency resolution for camera-related packages), or an unrelated environment issue similar to the emulator/SDK problems hit overnight.
- **⚠️ CRITICAL IMPLICATION: as of this handoff, there is NO CONFIRMED WORKING PLATFORM.** Both Android (MediaPipe pipeline, blocked on hand_detection/flutter analyze) and Windows (CNN pipeline, camera won't load) are currently non-functional. This must be the top priority to resolve in the next coding session — get ONE platform working end-to-end before anything else, since it directly affects whether there's a live demo at all for the presentation.

### Landmark Pipeline (Android path) — training done, integration in progress
- **Dataset**: switched from grassknoted to **ASL-HG** (36,000 images, 10 real signers, peer-reviewed, published Nov 2025, CC BY 4.0) for A-Z, uploaded to Kaggle as `crystalknt/signalink-asl-landmark-dataset`. Kept grassknoted's `del`/`space`/`nothing` folders as control-class supplements (grassknoted's sign-accuracy issue only affects real ASL letters, not app-specific control gestures).
- **Extraction**: MediaPipe `mp.solutions.hands` (legacy API — see environment notes below), 63 features (21 landmarks × x/y/z, normalized relative to wrist landmark 0). Result: 29,309 rows across 29 classes.
- **Critical finding — "nothing" class dropped**: only 3/3000 "nothing" images had a detectable hand (correct — "nothing" = empty frame by definition, no hand exists to detect). Decision: **train on 28 classes only (A-Z + del + space)**. Handle "nothing" at the app layer: when hand detection returns null (no hand found), that itself IS the "nothing" signal — no classification needed.
- **Training**: Sequential Dense NN (Input 63 → Dense 256 + Dropout 0.3 → Dense 128 + Dropout 0.2 → Softmax 28). Result: **100% validation accuracy** — flagged as likely optimistic (same-distribution train/val split), real-world testing is the true benchmark, NOT YET DONE.
- **Converted**: `landmark_model.tflite` (float32 [1,63] in, float32 [1,28] out) + `landmark_labels.json` (label→index map). Both files downloaded and placed in `flutter_app/assets/model/`.
- **Kaggle notebook**: committed successfully (Save & Run All) — `landmarks.csv`, `landmarks_28class.csv`, model files all persisted under the commit's Output tab as a safety net.

---

## 3. Flutter Integration — IN PROGRESS (the current blocker)

### First attempt: `hand_landmarker` package — ABANDONED
- Initially integrated `hand_landmarker` v2.2.0 (JNI bridge to Google's official MediaPipe Tasks Vision AAR)
- Code was correctly written (`mediapipe_service.dart`, `landmark_tflite_service.dart`, `recognition_router.dart`, wired into `recognition_screen.dart`)
- **Hard blocker found**: Google's MediaPipe Tasks Vision native library (`libmediapipe_tasks_vision_jni.so`) is **only compiled for arm64-v8a and armeabi-v7a — no x86/x86_64 build exists at all**. Confirmed by Claude Code directly inspecting the AAR's `jni/` folder in the pub cache.
- Tried to work around via ARM64 emulator — also failed: **Google's own QEMU2 emulator explicitly refuses to run an arm64 guest on an x86_64 host** (hard architecture check, not a config issue). Confirmed via `emulator -avd ... -verbose` showing: `FATAL | Avd's CPU Architecture 'arm64' is not supported by the QEMU2 emulator on x86_64 host.`
- Conclusion: `hand_landmarker` **would work correctly on a real physical Android phone** (which is ARM64), but cannot be tested on this Windows x86_64 machine via emulator, period. No config fixes this — it's two hard, independent walls (emulator + library).

### Second attempt: `hand_detection` package — CURRENTLY IN PROGRESS
- Switched to `hand_detection` package (Apache-2.0, verified publisher, ~10 likes — small/less-proven), which uses raw TFLite (`palm_detection.tflite` + `hand_landmark.tflite`) via `flutter_litert` + `opencv_dart` instead of Google's arm-only Tasks Vision AAR — should work on x86_64.
- **Real API differences found** (Claude Code read actual package source, not docs):
  - `HandDetector.create()`/`initialize()` — async, runs its own background isolate already (simpler than `hand_landmarker`)
  - Entry point: `detectFromCameraImage(cameraImage, rotation: CameraFrameRotation?) -> Future<List<Hand>>`
  - **Landmarks are pixel-space (x/y in original image pixels via `hand.imageWidth`/`imageHeight`), NOT normalized 0-1** like `hand_landmarker` gave — needed to add division by image dimensions before wrist-subtraction to match training-time normalization
  - `dispose()` is now `Future<void>` (async), not sync
- `mediapipe_service.dart` has been rewritten and hand-verified against this real API (not yet confirmed via `flutter analyze` due to tooling issues below)
- `recognition_router.dart` doc comments updated to remove stale `hand_landmarker` references

### Environment issues hit along the way (all resolved or being resolved)
1. **NDK corruption** — `C:\AndroidSdk\Sdk\ndk\28.2.13676358` had no `source.properties` file → fixed by deleting the folder, letting Gradle re-download
2. **Kaggle notebook data loss** (twice) — draft session ended without committing, wiped `/kaggle/working/`. Fixed by using checkpoint/resume logic + committing via "Save & Run All" immediately after each successful run.
3. **MediaPipe Python version conflicts** (Kaggle side) — `mediapipe==1.0.0` removed the legacy `mp.solutions` API entirely (confirmed via GitHub issue google-ai-edge/mediapipe#6192, still open/unresolved). Fixed by uninstalling tensorflow (which was the actual source of a cascading protobuf conflict when trying the new Tasks API) and pinning `mediapipe==0.10.14`, which still has `mp.solutions.hands`.
4. **SDK Manager download corruption** — Android Studio's own downloader corrupted the arm64-v8a system image download ("Not in GZIP format") twice. Fixed via manual browser download of the same URL + manual extraction into the correct SDK folder structure (had to fix folder nesting: files needed to be directly in `system-images\android-36\google_apis\arm64-v8a\`, not nested one level deeper).
5. **`flutter`/`dart` command hangs** — root cause found: a stale `flutter.bat.lock` file left behind after force-killing processes during earlier debugging, causing every subsequent `flutter` command to block forever waiting on a lock nobody would release. Also compounded by Windows Defender likely re-scanning `dart.exe` on every invocation. Fixes applied: removed stale lock, added Defender exclusions (Flutter SDK folder, pub cache, project folder), ran `flutter config --no-analytics`. `flutter --version` confirmed fast/working after these fixes. `flutter analyze` was still intermittently stalling as of last check (possibly genuine first-time dependency resolution for the new `opencv_dart`/`flutter_litert` tree, or still environmental — unresolved as of this handoff).

### Cross-platform note
`hand_landmarker`/`hand_detection` are Android-only (this package has no iOS binding either — not a concern, iOS was never in scope). Windows continues using the existing CNN pipeline via `recognition_router.dart`'s platform check. This was always the intended architecture (dual-pipeline), not a compromise.

---

## 4. Outstanding Feature Work (requested, prompt already drafted, not yet sent/confirmed done)

Combined Claude Code prompt covering:
1. **UI overflow fix** — `recognition_screen.dart` shows "BOTTOM OVERFLOWED BY 271 PIXELS" on some screen sizes (Column doesn't scroll, content exceeds height). Needs `SingleChildScrollView` or resizing.
2. **"Current Word" spelling display** — currently only the "Captured Signs" thumbnail strip exists; need a prominent text display showing concatenated letters (e.g. "YWET"), updating live, with `del`→remove last char, `space`→append space, plus a Save/Clear action.
3. **Persistent storage via Hive** — currently unclear whether History/settings persist across app restart or are only in-memory Riverpod state (needs Claude Code to confirm current state first). Requirements: every individual captured letter (not just finished words) should persist; finished words should persist to History; settings should persist. Must work identically on Android AND Windows (Hive is pure-Dart, should be automatic).
4. **Learn Signs — real images** — replace card-view grid with real reference images, one per class (A-Z + del + space), pulled from the user's own ASL-HG dataset (CC BY 4.0, needs attribution in About/credits). User needs to manually copy ~28 sample images into `flutter_app/assets/images/signs/` (folder already exists per pubspec.yaml) — NOT YET DONE, action item for the user.
5. **Settings screen audit** — buttons exist in UI but may not be functionally wired (e.g. confirm `sensitivity.confidenceThreshold` is live-adjustable). Claude Code should audit and report which settings are real vs. decorative before building more.
6. **Cross-platform requirement** — explicitly confirm all of the above (Hive, capture logging, settings) work on both Android and Windows via shared logic (e.g. at `recognition_screen.dart`/router level), not duplicated/platform-specific.

---

## 5. Current Blocking Decision Point

**⚠️ TOP PRIORITY, added at handoff time: the Windows CNN pipeline's camera also fails to load now** (exact error not yet captured — get this first in the next session, e.g. run `flutter run -d windows` and capture the actual exception/stack trace). This was previously assumed to be the safe fallback and is now also broken — meaning NEITHER platform is currently confirmed working. Diagnosing and fixing this (or confirming Android works) is now more urgent than continuing the `hand_detection` rewrite, since without at least one working platform there is no live demo possible.

Secondary, original blocking question: does `flutter analyze` succeed cleanly on the `hand_detection`-based rewrite (Android path)?

- **If Android via `flutter analyze` + emulator test succeeds** → that alone may be enough for a demo, even if Windows stays broken — prioritize accordingly.
- **If `flutter analyze`/`opencv_dart` continues to have build issues** → recommended fallback: **abandon `hand_detection`, revert to `hand_landmarker`** (known to work correctly, just needs real ARM hardware), and prioritize finding a physical Android device (borrow one, even briefly) over further package/emulator debugging.
- **Either way, fixing Windows's camera regression should be attempted in parallel/first if quick** — it may be a fast fix (e.g. a dependency conflict from the new `opencv_dart`/`flutter_litert`/`hand_detection` additions affecting `camera`/`camera_windows` resolution) and would restore a guaranteed-working demo path independent of the Android/emulator saga.

Given the Aug 7 deadline, the guiding principle from here: **get ONE platform (either one) confirmed working end-to-end, then stop and move to documentation** — don't keep debugging both simultaneously indefinitely.

---

## 6. Live-Test Checklist (once a working build is achieved, on ANY platform)

- Hand detected reliably in real/varied lighting (not just clean studio conditions)?
- Each letter A-Z locks in correctly via the capture gate at least once?
- `del` removes the last character correctly?
- `space` adds a space correctly?
- Confidence stays reasonably stable, not flickering wildly frame-to-frame?
- Compare specifically against CNN's known weak spots — does landmark-based do noticeably better on M/N, T/L/Y confusion pairs?
- Does "nothing" (no hand in frame) correctly produce no action, without needing to be classified?

---

## 7. Dissertation / Documentation Status

**NOT STARTED as of this handoff.** This is now a real risk given the deadline — code debugging consumed the full night session (approx. 2 AM–10 AM).

### Sections safe to write NOW (won't change regardless of coding outcome):
1. Problem Statement & Objectives
2. Literature/Dataset Review (grassknoted's T-sign issue — cited in prior research; ASL-HG's advantages; CC BY 4.0 licensing; reasoning for CNN→landmark pivot)
3. CNN Pipeline chapter (fully complete: architecture, training config, results, real-world gap analysis)
4. Landmark Methodology chapter (extraction approach, "nothing" class design decision and reasoning, training architecture/results with the 100%-accuracy caveat clearly stated)
5. **Challenges & Environment Debugging log** (genuinely strong content — see Section 3 above for the full list: mediapipe API removal, NDK corruption, Kaggle session loss + checkpoint fix, SDK download corruption, QEMU2 ARM/x86_64 hard incompatibility, package pivot from hand_landmarker to hand_detection, flutter.bat.lock hang. All real, all citable where GitHub issues were found, demonstrates genuine engineering judgment under constraints — this is dissertation-strength material, not a distraction from "real work.")

### Sections to draft as placeholders, fill in last:
6. Flutter Integration / Live Results — write structure now, leave bracketed placeholders for [final package used] and [live test results/screenshots]
7. Final evaluation numbers — same, fill in once live testing actually happens

### Recommended writing order:
Section 5 (Challenges log) → Section 2 (Lit/Dataset Review) → Section 3 (CNN chapter) → Section 4 (Landmark Methodology) → Section 1 (Problem Statement) → draft placeholders for 6-7 → circle back once live test completes.

---

## 8. Key File Locations (for reference in new chat)

```
D:\Projects\SignaLink_V2\flutter_app\
  ├── lib\services\
  │     ├── tflite_service.dart              (CNN, working)
  │     ├── frame_inference_isolate.dart      (CNN, working)
  │     ├── mediapipe_service.dart            (landmark, rewritten for hand_detection, unverified)
  │     ├── landmark_tflite_service.dart      (landmark model loader)
  │     └── recognition_router.dart           (platform switch)
  ├── lib\screens\recognition\recognition_screen.dart  (has overflow bug, needs Current Word UI)
  ├── assets\model\
  │     ├── signalink_model_int8.tflite / class_indices.json   (CNN)
  │     └── landmark_model.tflite / landmark_labels.json        (landmark)
  ├── assets\images\signs\   (exists in pubspec, empty — needs 28 sample images copied in manually)
  └── pubspec.yaml            (currently has hand_detection, opencv_dart, flutter_litert)
```

Kaggle notebook: `signalink-mediapipe-landmarks`, dataset `crystalknt/signalink-asl-landmark-dataset`, committed successfully with `landmarks_28class.csv`, `landmark_model.tflite`, `landmark_labels.json` in Output.

GitHub reference checked and found empty/not useful: `github.com/BoKu237723/Sign-Language` — a tutorial-derived scaffold (`computervisioneng/sign-language-detector-python` style), Python/OpenCV/pickle-based desktop demo, not portable to Flutter, nothing to integrate. Already reviewed, nothing further needed here.

---

## 9a. UPDATE — Session Continued (Physical Device Testing Reached)

**hand_detection/opencv_dart abandoned entirely** — hit a THIRD independent Windows-specific bug: `dartcv4`'s native build hook doesn't quote file paths, and the Windows username ("Khwa Nyo Thwe") contains spaces, causing a hard build failure. Reverted cleanly back to `hand_landmarker` 2.2.0. `flutter analyze` confirmed clean (one trivial `avoid_print` lint, fixed).

**Physical device acquired and connected**: Samsung Galaxy Tab A7 Lite (SM-T225) — ARM64 (MediaTek Helio P22T, Cortex-A53), Android 14 (API 34), 3GB RAM. Connected via USB-C, confirmed via `flutter devices` as `android-arm64`. This is the first real-hardware test of the MediaPipe pipeline.

**Live test results — real problems found, NOT yet resolved:**
1. **Lag**: `hand_landmarker`'s `detect()` is synchronous/blocking (not isolate-offloaded, per its own architecture), and the tablet's budget chipset struggles with this in real time. Likely fix (not yet applied): increase `_inferenceThrottle` in `recognition_screen.dart` from 250ms to something higher (500-800ms).
2. **Wrong predictions**: model detects a hand and produces a confidence score, but predicts incorrect letters. Pattern noticed: predictions skew toward `del`/`space` rather than actual letters — plausible cause under investigation: `del` (1701/3000 detected) and `space` (1625/3000 detected) had the most varied/loose hand shapes in training, making them a "catch-all" attractor region in feature space if live landmarks are even slightly off-distribution (different hand size/distance/angle than training, or orientation/mirroring mismatch).
3. **Ruled out**: coordinate-space mismatch is NOT the cause — confirmed via `hand_landmarker`'s own documentation that `Landmark.x/y` are already normalized 0.0-1.0 (matching training data convention), so the existing `mediapipe_service.dart` normalization code (direct wrist-subtraction, no division needed) is correct as written.
4. **Still untested hypotheses**: tablet orientation (portrait vs. landscape — code may assume phone-like portrait-lock), camera mirroring (training data was deliberately never horizontally flipped, per `train_model.py`'s comments — a mirrored live feed would flip handedness).
5. **No landmark visualization exists yet** — recognition_screen.dart only shows decorative `CornerGuides`, no actual overlay of the 21 detected points. A `CustomPainter`-based overlay was requested (not yet confirmed built) specifically to visually debug the orientation/mirroring hypotheses by seeing where MediaPipe thinks the hand actually is.

**Important clarification on emulator**: confirmed definitively that switching back to the x86_64 emulator is NOT a viable path to "fix" lag or camera quality — `hand_landmarker`'s native library has no x86_64 build at all (independent of camera source/quality), so the app would fail before processing any frame. The lag/accuracy issues must be fixed on real hardware (the tablet), not worked around via emulator.

**UI/Feature work — sent to Claude Code, IN PROGRESS as of this update:**
Confirmed current state (from Claude Code's audit):
- **No persistence exists at all** — no hive/shared_preferences/sqflite in pubspec.yaml; History, captured frames, settings, profile are all in-memory Riverpod state, reset on every app restart
- **Settings audit results**: Dark Mode = fully functional; Sensitivity/confidence threshold = fully functional, confirmed live-read in the capture gate; Camera Quality = UI-only, not wired to actual camera resolution; Offline Mode = disabled non-functional switch; Preferred Sign Language = not wired to UI at all (and no BSL model exists regardless); Profile name/email = functional in-session, not persisted
- **Agreed plan**: wire Camera Quality to actual `ResolutionPreset`, leave Preferred Sign Language alone (misleading to wire with no second model), convert Offline Mode to static text (no real "online mode" exists to toggle)
- **Learn Signs screen correction caught**: was reading labels from the CNN's `class_indices.json` (29 classes incl. "nothing") — corrected to read from `landmark_labels.json` (28 classes, matching the pipeline actually running). Image filename convention: `A.png`...`Z.png`, `del.png`, `space.png` — **user still needs to manually source/add these 28 images** from the ASL-HG dataset into `assets/images/signs/`.
- **Architecture note**: `recognition_screen.dart`'s `_updateCaptureGate` is already the single shared code path both pipelines (CNN/Windows and landmark/Android) funnel through — confirmed as the correct, no-new-plumbing-needed place to hook Hive "save every capture" logic for cross-platform consistency, satisfying the cross-platform requirement without extra work.
- Full task list given the go-ahead: (1) overflow fix, (2) Current Word display, (3) Hive persistence, (4) Learn Signs real images, (5) settings wiring per the agreed plan, (6) cross-platform verification. **Not yet confirmed complete as of this update** — was in-progress/about to be implemented.

**Documentation status**: separate chat now started for this, using this handoff doc + dissertation template + example dissertations + module guidelines + previously submitted Computing Part 1 (as md files) as grounding context.

---

## 9b. RESOLVED — Rotation Bug Found and Fixed, Recognition Now Working

**Root cause of ALL letter/landmark misdetection, confirmed and fixed:**

Diagnosed via direct empirical observation (hand held portrait, landmarks appeared landscape-oriented) plus source-level investigation. Confirmed by fetching and diffing against Google's own official reference implementation (`google-ai-edge/mediapipe-samples`, `HandLandmarkerHelper.kt`):

- **Bug**: `hand_landmarker` 2.2.0's native Kotlin (`MyHandLandmarker.kt`, `detectFromYuv()`) built a `Bitmap` from the raw, unrotated camera buffer, then passed `sensorOrientation` only as a metadata hint via `ImageProcessingOptions.setRotationDegrees()` — it never physically rotated the pixel buffer.
- **Google's own reference implementation does the opposite**: physically rotates the bitmap via `Matrix().postRotate(rotationDegrees)` + `Bitmap.createBitmap(..., matrix, true)` *before* building the MediaPipe image, and does NOT use `ImageProcessingOptions.setRotationDegrees()` at all for this purpose.
- Confirmed the CNN pipeline (`frame_inference_isolate.dart`) already handled this correctly via `img.copyRotate()` — only the MediaPipe/`hand_landmarker` path had the bug.
- Confirmed Dart-side data flow (sensorOrientation=90 for back camera) was correct at every layer (`recognition_screen.dart` → `recognition_router.dart` → `mediapipe_service.dart`) — the bug was isolated entirely to the third-party plugin's native Kotlin code.

**Fix applied**: vendored a patched fork of `hand_landmarker`'s native Kotlin (following the same precedent already established in this project via `third_party/camera_windows_patched/`), adding the Matrix-based physical bitmap rotation matching Google's own reference pattern, before checking whether the newer 3.0.1 version fixed it upstream (checked first as the cheaper option before committing to the fork).

**Result: CONFIRMED WORKING.** All 28 classes (A-Z + del + space) now detect with correct landmark alignment on physical hardware.

**This resolves the primary technical risk of the entire project.** The landmark-based pipeline is now the validated, working alternative to the CNN pipeline's real-world accuracy gap (88% val / ~30% real-world) — the core hypothesis of the whole architecture pivot (CNN → MediaPipe landmarks) is empirically confirmed correct.

**Devices used across testing tonight**: Samsung Galaxy Tab A7 Lite (SM-T225, budget ARM64, revealed the lag/throttle issue), Samsung Galaxy A04s (SM-A047F, budget ARM64, where the rotation bug was conclusively diagnosed via direct visual comparison of hand position vs. landmark overlay).

**Remaining known-lower-confidence area**: `space` gesture (open flat palm) had the lowest detection rate during training extraction (1625/3000 vs. ~1000/1000 for letters) — an inherent gesture-difficulty finding independent of the rotation bug, worth honest mention in evaluation/limitations even though the rotation fix should substantially help it too.

---

## 9. How to Use This Handoff

**For a new CODING chat:** upload this file, then say something like: "Continuing SignaLink from this handoff — I'm currently waiting on `flutter analyze` results for the `hand_detection` rewrite. Help me proceed from Section 5's decision point."

**For a new DOCUMENTATION chat:** upload this file, then say: "Help me write my dissertation using this project state, starting with Section 5 (Challenges/Debugging log) per the recommended order in Section 7."
