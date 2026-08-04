# blobs/

`libtensorflowlite_c-win.dll` — the native TensorFlow Lite C library that
`tflite_flutter` requires on Windows but does not bundle (per the package's
own README, Windows/Linux binaries must be supplied manually; only macOS
ships a prebuilt `.dylib`).

Sourced from the predecessor project's GitHub release (same TensorFlow Lite
C API the package still targets):
https://github.com/am15h/tflite_flutter_plugin/releases/download/v0.5.0/libtensorflowlite_c-win.dll

`windows/CMakeLists.txt` copies this file next to `flutter_app.exe` at build
time (`<build output>/blobs/`), which is where `Interpreter.fromAsset()`
looks for it at runtime.
