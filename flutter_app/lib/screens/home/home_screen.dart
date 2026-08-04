import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/history_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/feature_tile.dart';
import '../../widgets/app_bottom_nav.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final todayCount = ref.watch(todayCountProvider);
    final avgAccuracy = ref.watch(todayAverageAccuracyProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting(),
                        style: TextStyle(color: textMuted, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Welcome to SignaLink',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.profile),
                    child: Container(
                      width: 50,
                      height: 50,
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
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: "Today's Count",
                      value: '$todayCount',
                      caption: 'recognitions',
                      icon: Icons.check_circle_outline,
                      valueColor: textPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Avg. Accuracy',
                      value: avgAccuracy == null
                          ? '0%'
                          : '${(avgAccuracy * 100).round()}%',
                      caption: 'confidence',
                      icon: Icons.network_check_rounded,
                      valueColor: AppColors.statAccentGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                'FEATURES',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'What makes SignaLink different',
                style: TextStyle(color: textPrimary, fontSize: 15),
              ),
              const SizedBox(height: 14),

              FeatureTile(
                icon: Icons.bolt_rounded,
                title: 'Real-time Recognition',
                subtitle: '26 ASL letters, instant results',
                accentColor: AppColors.darkPrimary,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.loadingAi),
              ),
              const SizedBox(height: 10),
              const FeatureTile(
                icon: Icons.shield_outlined,
                title: '100% Offline',
                subtitle: 'No internet connection needed',
                accentColor: AppColors.statAccentGreen,
              ),
              const SizedBox(height: 10),
              FeatureTile(
                icon: Icons.history_rounded,
                title: 'Recognition History',
                subtitle: 'Review past sessions anytime',
                accentColor: AppColors.featureAccentOrange,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.history),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color valueColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final iconContainer =
        isDark ? AppColors.darkIconContainer : AppColors.lightIconContainer;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: textMuted, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.statAccentGreen, size: 15),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 36,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(caption, style: TextStyle(color: textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}
