import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/settings_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/settings_nav_row.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearHistory(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text(
          'This permanently deletes every saved recognition. This cannot '
          'be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    ref.read(historyProvider.notifier).clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('History cleared')));
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await signOut(ref);
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.auth, (route) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final profile = ref.watch(profileProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final chevronColor = isDark ? AppColors.navInactive : AppColors.lightNavInactive;
    final dividerColor = isDark ? AppColors.darkDivider : AppColors.lightDivider;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'Settings',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Material(
            color: card,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.avatarGradient,
                      ),
                      child: Text(
                        profile.initials,
                        style: const TextStyle(
                          color: AppColors.darkBackground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name.isEmpty ? 'Your Name' : profile.name,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.email.isEmpty
                                ? 'No email set'
                                : profile.email,
                            style: TextStyle(color: textMuted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: chevronColor),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          _SectionLabel('APPEARANCE', color: textMuted),
          const SizedBox(height: 12),
          _SettingsCard(
            color: card,
            child: _ToggleRow(
              title: 'Dark Mode',
              subtitle: 'Switch to dark theme',
              value: themeMode == ThemeMode.dark,
              textPrimary: textPrimary,
              textMuted: textMuted,
              onChanged: (value) {
                ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),
          const SizedBox(height: 24),

          _SectionLabel('CAMERA & RECOGNITION', color: textMuted),
          const SizedBox(height: 12),
          _SettingsCard(
            color: card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Camera Quality',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<CameraQuality>(
                    showSelectedIcon: false,
                    segments: [
                      for (final q in CameraQuality.values)
                        ButtonSegment(value: q, label: Text(q.label)),
                    ],
                    selected: {settings.cameraQuality},
                    onSelectionChanged: (selection) =>
                        settingsNotifier.setCameraQuality(selection.first),
                  ),
                ),
                Divider(height: 32, color: dividerColor),
                Text(
                  'Sensitivity',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<Sensitivity>(
                    showSelectedIcon: false,
                    segments: [
                      for (final s in Sensitivity.values)
                        ButtonSegment(value: s, label: Text(s.label)),
                    ],
                    selected: {settings.sensitivity},
                    onSelectionChanged: (selection) =>
                        settingsNotifier.setSensitivity(selection.first),
                  ),
                ),
                Divider(height: 32, color: dividerColor),
                _ToggleRow(
                  title: 'Mirror Camera',
                  subtitle: 'Flip the preview horizontally',
                  value: settings.mirrorCamera,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                  onChanged: settingsNotifier.setMirrorCamera,
                ),
                // Windows never populates a landmark overlay to show (see
                // windows_landmark_service.dart) — the toggle would be a
                // dead control there, so it's Android-only.
                if (!Platform.isWindows) ...[
                  Divider(height: 32, color: dividerColor),
                  _ToggleRow(
                    title: 'Landmark Overlay',
                    subtitle: 'Show detected hand points on the preview',
                    value: settings.showLandmarkOverlay,
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                    onChanged: settingsNotifier.setShowLandmarkOverlay,
                  ),
                ],
                Divider(height: 32, color: dividerColor),
                Row(
                  children: [
                    Icon(Icons.offline_bolt_rounded, color: textMuted, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Offline Mode',
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Recognition always runs fully on-device — '
                            'there is no network mode to switch to.',
                            style: TextStyle(color: textMuted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _SectionLabel('GENERAL', color: textMuted),
          const SizedBox(height: 12),
          _SettingsCard(
            color: card,
            child: Column(
              children: [
                _ToggleRow(
                  title: 'Haptic Feedback',
                  subtitle: 'Vibrate when a sign locks in',
                  value: settings.hapticFeedback,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                  onChanged: settingsNotifier.setHapticFeedback,
                ),
                Divider(height: 32, color: dividerColor),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () => _confirmClearHistory(context, ref),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade400,
                      alignment: Alignment.centerLeft,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Clear All History'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _SectionLabel('SUPPORT', color: textMuted),
          const SizedBox(height: 12),
          SettingsNavRow(
            icon: Icons.model_training_rounded,
            title: 'Model Information',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.modelInfo),
          ),
          const SizedBox(height: 10),
          SettingsNavRow(
            icon: Icons.menu_book_rounded,
            title: 'User Guide',
            subtitle: 'A quick walkthrough of how SignaLink works',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.userGuide),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _signOut(context, ref),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red.shade400,
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
    );
  }
}

/// A titled row with a trailing Switch — the exact Dark Mode row pattern,
/// pulled out since Mirror Camera, Landmark Overlay, and Haptic Feedback
/// all repeat it verbatim.
class _ToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Color textPrimary;
  final Color textMuted;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.textPrimary,
    required this.textMuted,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: textMuted, fontSize: 13)),
            ],
          ),
        ),
        Switch(
          value: value,
          activeTrackColor: AppColors.darkPrimary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionLabel(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  final Color color;

  const _SettingsCard({required this.child, required this.color});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }
}
