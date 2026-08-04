import 'dart:ui';

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/routes/app_routes.dart';

// Secondary text on this screen uses a light cyan tint rather than gray,
// per design spec, so it stays legible against the teal-to-navy gradient.
const _bodyTextColor = Color(0xFFB8F0E5);

class _FeaturePage {
  final IconData icon;
  final String title;
  final String body;
  final Color accent;

  const _FeaturePage({
    required this.icon,
    required this.title,
    required this.body,
    required this.accent,
  });
}

// Page 0 is branding-only (no entry here); pages 1-3 pull from this list
// via index - 1.
const _featurePages = [
  _FeaturePage(
    icon: Icons.bolt_rounded,
    title: 'Real-time Recognition',
    body:
        'Recognize all 26 ASL alphabet letters instantly, right on your '
        'device — no cloud, no delay.',
    accent: AppColors.darkPrimary,
  ),
  _FeaturePage(
    icon: Icons.shield_rounded,
    title: '100% Offline & Private',
    body: 'Your camera feed never leaves your device. No internet required, ever.',
    accent: AppColors.statAccentGreen,
  ),
  _FeaturePage(
    icon: Icons.history_rounded,
    title: 'Track Your Progress',
    body:
        'Every recognized sign is saved to your history so you can review '
        'your sessions and improve over time.',
    accent: AppColors.featureAccentOrange,
  ),
];

// Page 0 (branding) uses the same accent as page 1 for its dot/button.
const _pageAccents = [
  AppColors.darkPrimary,
  AppColors.darkPrimary,
  AppColors.statAccentGreen,
  AppColors.featureAccentOrange,
];

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextPage() {
    _controller.animateToPage(
      _currentPage + 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _getStarted() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.cameraPermission);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: _BackgroundCircles()),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context).copyWith(
                            dragDevices: {
                              PointerDeviceKind.touch,
                              PointerDeviceKind.mouse,
                            },
                          ),
                          child: PageView.builder(
                            controller: _controller,
                            itemCount: 4,
                            onPageChanged: (i) =>
                                setState(() => _currentPage = i),
                            itemBuilder: (context, i) => _buildPage(i),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 48,
                        child: _buildFooter(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(int index) {
    if (index == 0) return _buildBrandingPage();
    return _buildFeaturePage(_featurePages[index - 1]);
  }

  Widget _buildBrandingPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/images/signalink_logo.png',
              width: 120,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'SignaLink',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Bridging Signs. Connecting Lives.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Powered by Edge AI · Offline',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturePage(_FeaturePage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.accent.withValues(alpha: 0.2),
            ),
            child: Icon(page.icon, color: page.accent, size: 48),
          ),
          const SizedBox(height: 28),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _bodyTextColor,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final isLast = _currentPage == 3;
    final accent = _pageAccents[_currentPage];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            final active = i == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 24 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active
                    ? _pageAccents[i]
                    : Colors.white.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 200,
          height: 48,
          child: OutlinedButton(
            onPressed: isLast ? _getStarted : _nextPage,
            style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              side: BorderSide(color: accent, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text(
              isLast ? 'GET STARTED' : 'NEXT',
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 2-3 large, very faint circles for subtle background depth — deliberately
/// full-bleed (not width-capped like the foreground content) so they still
/// read correctly on a wide desktop window.
class _BackgroundCircles extends StatelessWidget {
  const _BackgroundCircles();

  @override
  Widget build(BuildContext context) {
    Widget circle(double size) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.04),
        ),
      );
    }

    return Stack(
      children: [
        Positioned(top: -80, right: -60, child: circle(260)),
        Positioned(bottom: 120, left: -100, child: circle(220)),
        Positioned(top: 320, right: -120, child: circle(300)),
      ],
    );
  }
}
