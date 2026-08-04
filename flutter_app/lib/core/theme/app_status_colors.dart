import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Semantic status colors (success/warning/error) that aren't part of the
/// stock Material [ColorScheme]. Registered as a ThemeData extension so
/// screens/widgets can reach them via `Theme.of(context).extension<AppStatusColors>()`
/// instead of importing AppColors directly.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  final Color success;
  final Color warning;
  final Color error;

  const AppStatusColors({
    required this.success,
    required this.warning,
    required this.error,
  });

  static const AppStatusColors standard = AppStatusColors(
    success: AppColors.success,
    warning: AppColors.warning,
    error: AppColors.error,
  );

  @override
  AppStatusColors copyWith({Color? success, Color? warning, Color? error}) {
    return AppStatusColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  @override
  AppStatusColors lerp(ThemeExtension<AppStatusColors>? other, double t) {
    if (other is! AppStatusColors) return this;
    return AppStatusColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

extension AppStatusColorsX on BuildContext {
  AppStatusColors get statusColors =>
      Theme.of(this).extension<AppStatusColors>()!;
}
