import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class _GuidePage {
  final IconData icon;
  final String title;
  final String body;

  const _GuidePage({
    required this.icon,
    required this.title,
    required this.body,
  });
}

// Page 2 ("How Recognition Works") is the one specifically design-spec'd —
// dark-navy icon container, #BAC0C6 body copy, elongated-pill page dots —
// applied to all four pages here so the guide reads as one consistent
// design rather than three old-style pages plus one new one.
const _pages = [
  _GuidePage(
    icon: Icons.front_hand_rounded,
    title: 'Welcome to SignaLink',
    body:
        'SignaLink recognizes the American Sign Language alphabet in '
        'real time, entirely on your device. This quick guide walks you '
        'through how it works, where your captures go, and how your '
        'privacy is protected.',
  ),
  _GuidePage(
    icon: Icons.bolt_rounded,
    title: 'How Recognition Works',
    body:
        'Open Recognition and point your camera at a hand sign, keeping '
        'it inside the corner guides. An on-device AI model checks the '
        'live feed continuously and shows the letter it recognizes along '
        'with a confidence score — no internet round-trip, just '
        'instant, local inference.',
  ),
  _GuidePage(
    icon: Icons.photo_library_rounded,
    title: 'Saved Images & Gallery',
    body:
        'Every time a new letter is recognized, SignaLink keeps a small '
        'snapshot of that moment in the "Captured Signs" strip on the '
        'Recognition screen. Tap any thumbnail to view it full-screen '
        'with its letter and confidence. Confirm a match and save it to '
        'History to build a lasting record of your sessions.',
  ),
  _GuidePage(
    icon: Icons.shield_rounded,
    title: 'Privacy & Offline by Design',
    body:
        'SignaLink runs 100% offline — the camera feed, the AI model, '
        'and every saved image stay on your device. Nothing is ever '
        'uploaded anywhere. You can confirm Offline Mode is on anytime '
        'from Settings.',
  ),
];

/// A short, swipeable "booklet" introducing how SignaLink works — reachable
/// from Settings > Support. Distinct from the Help screen: Help is a quick
/// reference for using Recognition day-to-day, this is a one-time onboarding
/// style walkthrough of the app's concepts.
class UserGuideScreen extends StatefulWidget {
  const UserGuideScreen({super.key});

  @override
  State<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends State<UserGuideScreen> {
  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pages.length - 1) {
      Navigator.of(context).pop();
      return;
    }
    _pageController.animateToPage(
      _page + 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _back() {
    _pageController.animateToPage(
      _page - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLastPage = _page == _pages.length - 1;
    final isDark = theme.brightness == Brightness.dark;
    final iconContainer =
        isDark ? AppColors.darkCard : AppColors.lightIconContainer;
    final bodyTextColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final inactiveDotColor = isDark ? AppColors.darkCard : AppColors.lightDivider;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Guide',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!isLastPage)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Skip'),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: iconContainer,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Icon(
                            page.icon,
                            color: AppColors.darkPrimary,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          page.body,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: bodyTextColor,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) {
                final active = i == _page;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.darkPrimary : inactiveDotColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: _page > 0 ? _back : null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkPrimary,
                          side: BorderSide(
                            color: AppColors.darkPrimary.withValues(
                              alpha: 0.4,
                            ),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkPrimary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(isLastPage ? 'Get Started' : 'Next'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
