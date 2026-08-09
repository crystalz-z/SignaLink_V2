import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../providers/profile_provider.dart';

/// The user's avatar — their picked photo if one has been saved
/// (profileProvider.avatarPath), initials on a gradient background
/// otherwise. Shared by Home (view-only, navigates to Profile) and Profile
/// (tap opens the image picker) so both stay in sync automatically since
/// they read the same provider.
class ProfileAvatar extends ConsumerWidget {
  final double size;
  final VoidCallback? onTap;

  /// Small decorative overlay (e.g. Profile's camera-icon badge) — purely
  /// visual; tapping it triggers the same [onTap] as the rest of the avatar.
  final Widget? badge;

  const ProfileAvatar({super.key, required this.size, this.onTap, this.badge});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final avatarPath = profile.avatarPath;
    final hasPhoto = avatarPath != null && File(avatarPath).existsSync();

    Widget circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: hasPhoto ? null : AppColors.avatarGradient,
        image: hasPhoto
            ? DecorationImage(
                image: FileImage(File(avatarPath)),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: hasPhoto
          ? null
          : Text(
              profile.initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.32,
                fontWeight: FontWeight.w700,
              ),
            ),
    );

    if (badge != null) {
      circle = Stack(
        clipBehavior: Clip.none,
        children: [circle, Positioned(right: -2, bottom: -2, child: badge!)],
      );
    }

    return onTap == null
        ? circle
        : GestureDetector(onTap: onTap, child: circle);
  }
}
