import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../models/settings_models.dart';
import '../../providers/profile_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/pill_segmented_control.dart';
import '../../widgets/settings_nav_row.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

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
                            profile.name,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'View & edit profile',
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dark Mode',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Switch to dark theme',
                        style: TextStyle(color: textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: themeMode == ThemeMode.dark,
                  activeTrackColor: AppColors.darkPrimary,
                  onChanged: (value) {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                  },
                ),
              ],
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
                PillSegmentedControl<CameraQuality>(
                  values: CameraQuality.values,
                  selected: settings.cameraQuality,
                  labelBuilder: (q) => q.label,
                  onChanged: settingsNotifier.setCameraQuality,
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
                PillSegmentedControl<Sensitivity>(
                  values: Sensitivity.values,
                  selected: settings.sensitivity,
                  labelBuilder: (s) => s.label,
                  onChanged: settingsNotifier.setSensitivity,
                ),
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
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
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
