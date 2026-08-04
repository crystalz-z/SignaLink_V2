# Project Overview

**Purpose:** SignaLink is a final-year BSc Computer Science project (University of Sunderland) that recognizes American Sign Language (ASL) alphabet gestures in real time from a live camera feed, fully on-device (offline, no cloud inference).

**Technologies:**
- **App:** Flutter/Dart, Riverpod (state management), `tflite_flutter`, `camera` plugin (with a locally patched `camera_windows` for Windows frame streaming).
- **AI:** Python, TensorFlow/Keras, MobileNetV2 transfer learning, TensorFlow Lite (FP16 and INT8 quantized exports).
- **Dataset:** Kaggle "ASL Alphabet" (grassknoted) for training, "ASL Alphabet Test" (danrasband) as a held-out real-world test set. 29 classes: A–Z plus `del`/`nothing`/`space`.

**Current architecture:** Camera → Flutter UI → background isolate (preprocessing) → TFLite interpreter (INT8 model) → prediction → UI update. The Keras→TFLite pipeline is a separate offline Python workflow whose output (`.tflite` + `class_indices.json`) is copied into Flutter as static assets.

**Current development stage:** Functional, actively iterated. Core screens, navigation, theming, camera capture, and on-device inference are implemented and wired together. The model has gone through multiple retraining/requantization passes (see `ai_model/retrain.log`, `checkpoint_stage1/2.keras`). Windows desktop is the primary dev/test target due to the patched camera plugin. Some features (history persistence depth, word formation, TTS) are partial/optional per the README's own feature list.

---

# Repository Structure

**`flutter_app/`** — The Flutter application (active, primary product surface). Contains `lib/` (app source), `assets/` (bundled model + images), `android/ios/linux/macos/windows/web/` (platform shells), `test/`, and `third_party/camera_windows_patched/` (vendored plugin fork). This is where day-to-day development happens.

**`ai_model/`** — Python ML pipeline (active). `dataset/` holds the Kaggle training/test images (large, git-managed or gitignored bulk data), `training/` holds the training/conversion/benchmark scripts, `models/` holds Keras checkpoints and training logs, `tflite/` holds the converted `.tflite` outputs before they're copied into the Flutter app.

**`docs/`** — Hand-maintained, per-folder developer docs for the Flutter app (`app.md`, `models.md`, `providers.md`, `screens.md`, `services.md`, `training.md`) plus two technical summary write-ups (`signalink_summary.md`, `signalink_final_summary.md`). Active and the best entry point for understanding any one Flutter subfolder in depth.

**`figma/`** — Exported PNG mockups (light/dark) for every screen. Reference-only design artifacts, not code.

**`documentation/`, `report/`, `poster/`, `screenshots/`** — University coursework deliverables (assignment briefs, guides, dissertation/report material, poster, screenshots for write-ups). Legacy/administrative, not part of the running system.

**`testing/`, `tflite/` (top-level)** — Currently empty placeholder directories referenced by `ARCHITECTURE.md`/`README.md` but not yet populated. Treat as not-yet-active.

**`ARCHITECTURE.md`, `README.md`, `UIDESIGN.md`** — Root-level planning/reference docs. Note: `ARCHITECTURE.md`'s folder diagrams (e.g. a `services/camera_service.dart`, `core/constants/`) describe an earlier intended layout and don't exactly match the current `flutter_app/lib/` tree — prefer the actual tree and `docs/*.md` over these diagrams when they conflict.

---

# Important Components

- **`flutter_app/lib/main.dart`** — App entry point; wraps `SignaLinkApp` in a Riverpod `ProviderScope`.
- **`flutter_app/lib/app.dart`** — Root `MaterialApp` widget: theming, routing, custom scroll behavior.
- **`flutter_app/pubspec.yaml`** — Dependency manifest; declares the bundled model/asset paths and the `camera_windows` local path override.
- **`flutter_app/lib/services/tflite_service.dart`** — Loads the INT8 TFLite model and label map (`class_indices.json`) from assets; exposes quantization scale/zero-point.
- **`flutter_app/lib/services/frame_inference_isolate.dart`** — Runs preprocessing (crop/resize/rotate) and the actual interpreter call in a background isolate so inference never blocks the UI thread.
- **`flutter_app/lib/services/recognition_service.dart`** — Bridges camera frames (both `CameraImage` and raw RGBA on Windows) to the isolate and returns a `FrameRecognition` (letter + confidence + preview bytes).
- **`flutter_app/lib/core/routes/app_routes.dart`** — Central named-route table for all screens.
- **`flutter_app/lib/providers/*`** — Riverpod providers for recognition state, history, captured frames, settings, theme.
- **`flutter_app/assets/model/`** — Deployed model assets: `signalink_model_int8.tflite` (used at runtime), `signalink_model_fp16.tflite`, `class_indices.json`.
- **`ai_model/training/train_model.py`** — Trains the MobileNetV2-based classifier (head training + fine-tuning stages) on `dataset/train`.
- **`ai_model/training/convert_to_tflite.py`** — Converts a trained `.keras` checkpoint to FP16 and INT8 TFLite models (INT8 uses a representative dataset from `dataset/train`).
- **`ai_model/training/quick_retrain.py`, `dataset_audit.py`, `benchmark_tflite.py`, `compare_old_new_tflite.py`** — Supporting scripts for fast retrains, dataset sanity checks, latency/accuracy benchmarking, and comparing model versions.
- **`ai_model/models/signalink_asl_model.keras`, `checkpoint_stage1/2.keras`** — Trained model checkpoints at various stages; `class_indices.json` maps class names to output indices.
- **`ai_model/TRAINING_SETUP.md`** — Step-by-step guide to installing deps, fetching the Kaggle datasets, and running training locally.
- **`docs/*.md`** — Per-folder documentation entry points (see Repository Structure above).

---

# AI Pipeline

```
Kaggle ASL dataset (dataset/train, dataset/test_real_world)
        │
        ▼
train_model.py  — MobileNetV2 transfer learning (head + fine-tune stages)
        │
        ▼
Keras model (ai_model/models/*.keras)
        │
        ▼
convert_to_tflite.py  — FP16 + INT8 quantized export
        │
        ▼
ai_model/tflite/*.tflite  →  copied into flutter_app/assets/model/
        │
        ▼
tflite_service.dart  — loads interpreter + labels
        │
        ▼
frame_inference_isolate.dart  — preprocess frame + run interpreter (background isolate)
        │
        ▼
recognition_service.dart  — returns letter + confidence to UI
        │
        ▼
Recognition screen — displays predicted letter / confidence
```

---

# Flutter Architecture

- **UI (`lib/screens/`):** One folder per screen (splash, home, camera_permission, camera_error, recognition, recognition_success, history, settings, profile, about, help, learn_signs, model_info, user_guide, image_viewer). Screens are presentation-only; they read state via Riverpod and delegate work to services.
- **Services (`lib/services/`):** Owns everything TFLite/camera-frame related — model loading, background-isolate preprocessing, and inference orchestration. Kept independent of widget/UI code.
- **Providers (`lib/providers/`):** Riverpod state layer connecting services to the UI — recognition results, capture history, saved frames, settings, theme mode.
- **Widgets (`lib/widgets/`):** Small reusable UI pieces (nav bar, confidence bar, history tile, corner guides for the camera overlay, etc.), shared across screens.
- **Assets (`flutter_app/assets/`):** Bundled TFLite model + labels (`assets/model/`) and images (`assets/images/`), declared in `pubspec.yaml`.
- **Inference flow:** Camera plugin (or the patched `camera_windows` on desktop) streams frames → `RecognitionService` hands each frame to a background isolate → isolate preprocesses and runs the TFLite interpreter → result flows back through providers to the Recognition screen UI.

---

# Current Status

**Completed:** Full screen set and navigation (splash → permission → home → recognition → history/settings/etc.), theming (light/dark), on-device TFLite inference wired end-to-end, Windows desktop camera streaming via the patched plugin, captured-frame gallery/viewer, multiple training/retraining passes with INT8 export.

**Experimental / in flux:** Model retraining/quantization is actively being iterated (`retrain.log`, multiple checkpoint files, a `convert_to_tflite.py` note about which checkpoint is "the actual" one) — treat the shipped `.tflite` as a moving target, not final.

**Unfinished / placeholder:** Top-level `testing/` and `tflite/` directories are empty (referenced in docs but not populated). Optional README features (word formation, text-to-speech, cloud sync) are not evident in the current `lib/` tree.

**Known issues / quirks:**
- `flutter_app/lib/` contains a stray directory literally named `{core` (and similar) — leftover from a shell brace-expansion command that didn't expand as intended. It's dead/empty and safe to ignore or delete; don't mistake it for a real package folder.
- `ARCHITECTURE.md`'s folder diagrams don't match the real `lib/` layout (e.g., no `core/constants/`, no standalone `camera_service.dart`) — it documents original intent, not current state.
- `convert_to_tflite.py` currently points at `checkpoint_stage2.keras` rather than `signalink_asl_model.keras`, per an in-file note explaining the two diverged during a preprocessing change.

---

# Entry Points

- Read `docs/app.md` first for the Flutter app's high-level shape, then the matching `docs/*.md` (screens/providers/services/models) for the subfolder you're touching.
- `flutter_app/lib/main.dart` → `app.dart` → `core/routes/app_routes.dart` to trace app startup and navigation.
- `ai_model/TRAINING_SETUP.md` to get the Python training pipeline running locally.
- `ai_model/training/train_model.py` and `convert_to_tflite.py` to understand model training/export end-to-end.
- `docs/signalink_final_summary.md` for the full dissertation-style technical summary.

---

# Notes

- Prefer `docs/*.md` and the actual `flutter_app/lib/` tree over `ARCHITECTURE.md`'s diagrams when they disagree — the latter reflects original planning, not current code.
- The INT8 model is the one actually loaded at runtime (`tflite_service.dart`); FP16 is bundled alongside it but not the active path.
- Model files (`.keras`, `.tflite`) and the dataset under `ai_model/dataset/` are large binary/data assets — don't read or diff them like source code.
- `documentation/`, `report/`, `poster/` are academic submission artifacts (University of Sunderland CET300 coursework), unrelated to runtime code — safe to ignore for code changes.
- Windows is the primary desktop dev target and depends on the vendored `third_party/camera_windows_patched` plugin (with an accompanying native DLL in `flutter_app/blobs/`) because upstream `camera_windows` doesn't support live frame streaming.
