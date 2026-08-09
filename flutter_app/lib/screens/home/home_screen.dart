import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../models/history_entry.dart';
import '../../providers/history_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/profile_avatar.dart';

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
    final recentHistory = ref.watch(historyProvider).take(3).toList();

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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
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
                  ),
                  const SizedBox(width: 12),
                  // Display-only — no navigation. Profile is reachable only
                  // via the Settings profile card now.
                  const ProfileAvatar(size: 44),
                ],
              ),
              const SizedBox(height: 20),

              const _SignOfTheDayCard(),
              const SizedBox(height: 16),

              Row(
                children: const [
                  Expanded(
                    child: _StatPlaceholderCard(
                      icon: Icons.local_fire_department_rounded,
                      value: '3',
                      label: 'Day streak',
                      color: AppColors.featureAccentOrange,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatPlaceholderCard(
                      icon: Icons.emoji_events_rounded,
                      value: '12',
                      label: 'Signs learned',
                      color: AppColors.statAccentGreen,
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

              const _FeaturesSlider(),
              const SizedBox(height: 24),

              Text(
                'RECENT ACTIVITY',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              if (recentHistory.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Nothing saved yet — recognitions you save will show up '
                    'here.',
                    style: TextStyle(color: textMuted, fontSize: 13),
                  ),
                )
              else
                for (final entry in recentHistory)
                  _RecentActivityRow(entry: entry),
              const SizedBox(height: 24),

              Text(
                'TIPS',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              const _TipCard(
                icon: Icons.wb_sunny_rounded,
                text: 'Good, even lighting helps the model see your hand '
                    'shape clearly.',
                color: AppColors.featureAccentOrange,
              ),
              const SizedBox(height: 10),
              const _TipCard(
                icon: Icons.crop_free_rounded,
                text: 'Keep your hand centered in the frame and hold each '
                    'sign steady for a moment.',
                color: AppColors.darkPrimary,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}

/// Decorative tip row — same non-functional filler role as
/// [_StatPlaceholderCard].
class _TipCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _TipCard({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: textPrimary, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Decorative daily-letter card — non-functional (no navigation, no
/// persisted "seen" state), just a gradient-accented fill for the space
/// the old Start Signing CTA left behind. The Scan tab (bottom nav) is now
/// the only way into Recognition from Home. Letter is deterministic per
/// calendar day (day-of-year modulo 26), not random per rebuild.
class _SignOfTheDayCard extends StatelessWidget {
  const _SignOfTheDayCard();

  static const _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  String get _todaysLetter {
    final now = DateTime.now();
    final dayOfYear = now
        .difference(DateTime(now.year, 1, 1))
        .inDays;
    return _letters[dayOfYear % _letters.length];
  }

  @override
  Widget build(BuildContext context) {
    final letter = _todaysLetter;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.ctaGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SIGN OF THE DAY',
                  style: TextStyle(
                    color: AppColors.darkBackground.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'The letter "$letter"',
                  style: const TextStyle(
                    color: AppColors.darkBackground,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Open Learn Signs to see how it\'s formed.',
                  style: TextStyle(
                    color: AppColors.darkBackground.withValues(alpha: 0.75),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.darkBackground.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(
              letter,
              style: const TextStyle(
                color: AppColors.darkBackground,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Decorative stat tile (streak / signs-learned) — static placeholder
/// numbers, no backing provider, matching the spec's "decorative,
/// non-functional is fine" allowance for filling Home's empty space.
class _StatPlaceholderCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatPlaceholderCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureSliderCard {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _FeatureSliderCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}

const _sliderCards = [
  _FeatureSliderCard(
    icon: Icons.bolt_rounded,
    title: 'Real-time ASL',
    description: 'Recognize signs instantly, right on your device.',
    color: AppColors.darkPrimary,
  ),
  _FeatureSliderCard(
    icon: Icons.shield_rounded,
    title: '100% Offline',
    description: 'No internet connection needed, ever.',
    color: AppColors.statAccentGreen,
  ),
  _FeatureSliderCard(
    icon: Icons.history_rounded,
    title: 'Track Progress',
    description: 'Review your recognition history anytime.',
    color: AppColors.featureAccentOrange,
  ),
];

/// Swipeable "FEATURES" cards with dot indicators — fills the space
/// previously taken by a single static feature row.
class _FeaturesSlider extends StatefulWidget {
  const _FeaturesSlider();

  @override
  State<_FeaturesSlider> createState() => _FeaturesSliderState();
}

class _FeaturesSliderState extends State<_FeaturesSlider> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 140,
          child: PageView.builder(
            controller: _controller,
            itemCount: _sliderCards.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _FeatureSliderCardView(card: _sliderCards[i]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_sliderCards.length, (i) {
            final active = i == _page;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active
                    ? _sliderCards[i].color
                    : _sliderCards[i].color.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _FeatureSliderCardView extends StatelessWidget {
  final _FeatureSliderCard card;

  const _FeatureSliderCardView({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            card.color.withValues(alpha: 0.85),
            card.color.withValues(alpha: 0.55),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(card.icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  card.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One row in "Recent Activity" — text only (letter/word + relative time),
/// deliberately no confidence bar, unlike History's full HistoryTile.
class _RecentActivityRow extends StatelessWidget {
  final HistoryEntry entry;

  const _RecentActivityRow({required this.entry});

  String _relativeTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.statAccentGreen,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              entry.letter,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          Text(
            _relativeTime(entry.timestamp),
            style: TextStyle(color: textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
