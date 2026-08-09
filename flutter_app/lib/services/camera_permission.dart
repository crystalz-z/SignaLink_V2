import 'package:permission_handler/permission_handler.dart';

/// Whether the OS camera-permission dialog has already been shown once this
/// app session (process lifetime), regardless of the outcome. Module-level
/// so it's shared across every caller (camera_permission_screen.dart,
/// loading_ai_screen.dart, recognition_screen.dart) rather than each
/// tracking its own — the point is a single, app-wide "have we already
/// asked" guard, not a per-screen one.
bool _requestedThisSession = false;

/// Ensures camera permission is granted, prompting the OS dialog at most
/// once per app session. Call this before any `CameraController.initialize()`
/// (or `availableCameras()`, on platforms where enumeration itself needs the
/// permission) — the `camera` plugin's own `initialize()` has its own
/// internal Android permission-request logic that fires independently of
/// this, so checking status *first* and only calling [Permission.camera]'s
/// `request()` when genuinely needed is what keeps `initialize()` from ever
/// triggering that internal prompt itself (it only prompts when permission
/// isn't yet granted).
///
/// Returns true if permission is (now) granted. If the user already denied
/// once this session, or the OS has permanently denied it, subsequent calls
/// return the current status without prompting again — re-showing the OS
/// dialog on every retried camera candidate or every screen visit is
/// exactly the duplicate-prompt behavior this exists to prevent.
Future<bool> ensureCameraPermission() async {
  final status = await Permission.camera.status;
  if (status.isGranted) return true;
  if (status.isPermanentlyDenied || _requestedThisSession) return false;
  _requestedThisSession = true;
  final result = await Permission.camera.request();
  return result.isGranted;
}

/// Read-only status check — never prompts. Used to decide, before ever
/// touching the camera, whether the Scan flow can skip straight to Loading
/// AI or needs to detour through the Camera Permission screen first.
Future<bool> hasCameraPermission() async {
  return (await Permission.camera.status).isGranted;
}
