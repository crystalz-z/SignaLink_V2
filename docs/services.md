# Services

## What this folder does
This folder contains the bridge between the Flutter UI and the TensorFlow Lite model. It owns model loading, preprocessing, and the background inference worker used for live recognition.

## Main files
- tflite_service.dart: loads the quantized TFLite model, reads the class index labels, and exposes the interpreter metadata needed for inference.
- recognition_service.dart: wraps the live camera frame input and sends it into the background inference worker.
- frame_inference_isolate.dart: implements the persistent background isolate, frame preprocessing, and model invocation.

## Key classes/functions
- TFLiteService: loads the INT8 model from assets, reads output quantization parameters, and exposes the interpreter address and label list to the worker isolate.
- RecognitionService: converts camera frames into a format the worker can process and returns the recognized letter/confidence back to the UI.
- FrameInferenceWorker: maintains one long-lived isolate for repeated inference calls instead of spawning a new isolate per frame.
- _runFrameInference: performs center-crop, resize, tensor upload, inference, and output dequantization in the worker isolate.

## Connections to other folders
The services layer is called by the recognition screen and feeds state updates into the recognition provider; it also depends on the model assets in flutter_app/assets/model.
