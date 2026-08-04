# SignaLink Copilot context

SignaLink is a Flutter-first, offline ASL alphabet recognition app that runs a quantized TensorFlow Lite model on-device for live camera inference. The app is split between a camera-driven recognition flow in Flutter and an AI training/conversion pipeline in Python, with the model assets checked into the repo for the mobile app to load directly.

## Tech stack
- Flutter + Dart for the cross-platform app UI and state flow.
- Riverpod for app state and providers.
- camera + tflite_flutter for live camera input and on-device inference.
- Python + TensorFlow/Keras for training, conversion, and benchmarking.
- MobileNetV2 transfer learning, exported to TFLite for deployment.

## Folder structure
- flutter_app/lib: app entrypoint, routing, screens, providers, services, models, widgets.
- flutter_app/assets/model: packaged TFLite model and class index labels.
- ai_model/training: training, conversion, benchmarking, and dataset audit scripts.
- ai_model/models and ai_model/tflite: trained Keras model, exported TFLite artifacts.

## Key architectural decisions
- Inference is kept in a persistent background isolate rather than using compute(), because the interpreter re-attachment pattern is fragile with short-lived isolates and can silently produce incorrect predictions.
- The recognition screen uses a sustained-confidence capture gate: a letter is only saved once it remains the top prediction above threshold for a short window, which reduces spurious captures.
- The shipped model is INT8-quantized for deployment size/latency benefits, while the app reads quantization scale/zero-point from the model tensor metadata instead of hardcoding values.
- Preprocessing must match the training pipeline: the app feeds a center-cropped, resized RGB image to the model and should not introduce extra normalization beyond the model’s expected input contract.

## Gotchas and constraints
- Do not replace the isolate-based inference path with compute() or other ad-hoc async wrappers; it breaks the interpreter attachment logic.
- The app expects the model input tensor to be uint8 RGB [1, 224, 224, 3] with the same preprocessing assumptions as the training/export pipeline.
- The capture gate intentionally delays persistence until a stable hold is achieved; avoid changing it without understanding the UI/UX impact.
- Keep docs and code changes aligned with the existing folder boundaries: Flutter app logic lives under flutter_app/lib, AI pipeline artifacts under ai_model.
