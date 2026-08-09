import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';

const _iconBg = Color(0xFFEAF8F7);
const _iconColor = Color(0xFF77D4CE);
const _errorBadgeColor = Color(0xFFF05252);
const _titleColor = Color(0xFF0F172A);
const _bodyColor = Color(0xFF64748B);
const _gradientStart = Color(0xFF49C4B7);
const _gradientEnd = Color(0xFF358586);
const _outlineBorderColor = Color(0xFFE2E8F0);

/// Shown wherever camera initialization fails, via [CameraErrorDialog.show],
/// rather than navigating to a dedicated full-screen route — the caller
/// (e.g. the Camera Permission screen) stays underneath and is still there,
/// with its own "Not Now" escape hatch, once this is dismissed.
class CameraErrorDialog extends StatefulWidget {
  const CameraErrorDialog({super.key, this.onRetry});

  final Future<void> Function()? onRetry;

  static Future<void> show(
    BuildContext context, {
    Future<void> Function()? onRetry,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => CameraErrorDialog(onRetry: onRetry),
    );
  }

  @override
  State<CameraErrorDialog> createState() => _CameraErrorDialogState();
}

class _CameraErrorDialogState extends State<CameraErrorDialog> {
  bool _retrying = false;

  Future<void> _tryAgain() async {
    setState(() => _retrying = true);
    try {
      if (widget.onRetry != null) {
        await widget.onRetry!();
        return;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('noCameraFound', 'No camera was detected.');
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).pushReplacementNamed(AppRoutes.loadingAi);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Still can\'t reach the camera.')),
      );
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  void _openAppSettings() {
    // TODO(camera-integration): wire up to a platform settings deep-link
    // (e.g. the permission_handler package's openAppSettings()) once that
    // dependency is added. For now, just point the user in the right
    // direction.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Enable camera access for SignaLink in your device settings.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _iconBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: _iconColor,
                        size: 40,
                      ),
                    ),
                    Positioned(
                      right: -6,
                      bottom: -6,
                      child: Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: _errorBadgeColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Camera Unavailable',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _titleColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Unable to access the camera. It may be in use by another '
                'app, or camera permission was denied.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _bodyColor, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [_gradientStart, _gradientEnd],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _retrying ? null : _tryAgain,
                      child: Center(
                        child: _retrying
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.refresh_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Try Again',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: _openAppSettings,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _outlineBorderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Open App Settings',
                    style: TextStyle(
                      color: _titleColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
