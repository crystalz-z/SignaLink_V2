import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../services/camera_permission.dart';
import '../camera_error/camera_error_screen.dart';

class CameraPermissionScreen extends StatefulWidget {
  const CameraPermissionScreen({super.key});

  @override
  State<CameraPermissionScreen> createState() =>
      _CameraPermissionScreenState();
}

class _CameraPermissionScreenState extends State<CameraPermissionScreen> {
  bool _checking = false;

  Future<void> _requestPermission() async {
    setState(() => _checking = true);
    try {
      // The one and only place the OS permission dialog is ever triggered
      // — Loading AI and Recognition both assume permission is already
      // settled by the time they run and never prompt themselves.
      final granted = await ensureCameraPermission();
      if (!granted) {
        if (!mounted) return;
        await CameraErrorDialog.show(context);
        return;
      }
      // Also probes for a real camera on this device/platform, now that
      // permission is confirmed. A genuinely missing or inaccessible
      // camera shows the Camera Error dialog instead of pushing the user
      // into a broken Recognition screen.
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraException('noCameraFound', 'No camera was detected.');
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.loadingAi);
    } catch (_) {
      if (!mounted) return;
      await CameraErrorDialog.show(context);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 3),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: colorScheme.primary,
                  size: 40,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Camera Access Required',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'SignaLink needs camera access to recognize ASL gestures '
                'in real-time. Your camera feed is processed entirely '
                'on-device.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '100% Offline — No data leaves your device',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 3),
              ElevatedButton(
                onPressed: _checking ? null : _requestPermission,
                child: _checking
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
                    : const Text('Allow Camera Access'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed(AppRoutes.home),
                child: const Text('Not Now'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
