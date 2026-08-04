# Camera Windows Plugin (SignaLink vendored copy — patched)

This is a vendored copy of
[yushulx/flutter_camera_windows](https://github.com/yushulx/flutter_camera_windows)
at commit `5cb2e2acc2932a8d85b318b593661046152a424f`, used because the
official `camera_windows` plugin has no live frame-streaming support (added
in v0.2.5, reverted in v0.2.6 as broken/unexposed), which SignaLink's
Recognition screen needs to feed the TFLite pipeline. See
[recognition_screen.dart](../../lib/screens/recognition/recognition_screen.dart)
for how it's used.

It's vendored locally (rather than referenced via git dependency) because it
carries one small patch beyond upstream, in
`windows/capture_controller.cpp`'s `OnEvent`: when `MF_CAPTURE_ENGINE_PREVIEW_STARTED`
fires with a **failure** HRESULT (e.g. `MF_E_TRANSFORM_NOT_FOUND` — no Media
Foundation transform available to decode/convert a given camera's native
format, which happened with this project's test machine's built-in webcam),
the original code silently does nothing, leaving `CameraController.initialize()`
awaiting a `CameraInitializedEvent` that never arrives — an unrecoverable
hang instead of a catchable error. The patch surfaces that failure so it
becomes a normal `CameraException` instead.

test/ and example/ were dropped since they aren't needed for a path
dependency; only `pubspec.yaml`, `lib/`, and `windows/` are kept.

---

# Camera Windows Plugin

The Flutter Camera Windows Plugin project is ported from [camera_windows](https://github.com/flutter/packages/tree/main/packages/camera/camera_windows). It provides a temporary solution for solving the known [issue #97542](https://github.com/flutter/flutter/issues/97542): Support for image streaming is not yet implemented. With the plugin, you can get the camera frames for image processing.

## Usage
1. In `pubspec.yaml` of your flutter project, add the following dependency:

    ```yaml
    camera_windows: 
        git:
        url: https://github.com/yushulx/flutter_camera_windows.git
    ```
2. Create a `StreamSubscription<FrameAvailabledEvent>` to receive the camera frames for image processing:

    ```dart
    void _onFrameAvailable(FrameAvailabledEvent event) {
        if (mounted) {
            Map<String, dynamic> map = event.toJson();
            final Uint8List? data = map['bytes'] as Uint8List?;
            // image processing
        }
    }

    StreamSubscription<FrameAvailabledEvent>? _frameAvailableStreamSubscription;
    _frameAvailableStreamSubscription?.cancel();
      _frameAvailableStreamSubscription =
          (CameraPlatform.instance as CameraWindows)
              .onFrameAvailable(cameraId)
              .listen(_onFrameAvailable);
    ```

    **Note: To avoid blocking the main thread, you need to move heavy computation to a worker thread: Dart isolate or native thread implemented in platform-specific code. The example demonstrates how to use Dynamsoft Barcode Reader to scan barcode and QR codes. The barcode decoding method is implemented using C++ thread and task queue.**