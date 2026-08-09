import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../services/camera_permission.dart';
import 'app_routes.dart';

/// Shared entry point into the Scan flow — used by the bottom nav's Scan
/// tab, the only way into Recognition from Home now, so the
/// session/permission gating only lives in one place.
///
/// Not logged in -> Auth screen. Logged in but camera permission not yet
/// granted -> Camera Permission screen (which itself is the only place that
/// ever prompts the OS dialog). Already granted -> straight to Loading AI,
/// skipping the permission screen and its dialog entirely.
Future<void> navigateToScan(BuildContext context, WidgetRef ref) async {
  final userId = ref.read(currentUserProvider);
  if (userId == null) {
    Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
    return;
  }
  final granted = await hasCameraPermission();
  if (!context.mounted) return;
  Navigator.of(context).pushReplacementNamed(
    granted ? AppRoutes.loadingAi : AppRoutes.cameraPermission,
  );
}
