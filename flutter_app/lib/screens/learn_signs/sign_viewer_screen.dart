import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import 'learn_signs_screen.dart' show displayLabelForSign;

/// Full-screen, swipeable viewer for every sign Learn Signs lists — opened
/// by tapping a sign card, pre-navigated to that card's index. Mirrors the
/// pattern CapturedFrameViewerScreen uses for captured-frame browsing.
class SignViewerScreen extends StatefulWidget {
  final List<String> labels;
  final int initialIndex;

  const SignViewerScreen({
    super.key,
    required this.labels,
    required this.initialIndex,
  });

  /// Matches the fade transition used by AppRoutes.generateRoute elsewhere
  /// in the app, so this contextual push feels like the rest of navigation.
  static Route<void> route(List<String> labels, int initialIndex) {
    return PageRouteBuilder(
      pageBuilder: (_, _, _) =>
          SignViewerScreen(labels: labels, initialIndex: initialIndex),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 250),
    );
  }

  @override
  State<SignViewerScreen> createState() => _SignViewerScreenState();
}

class _SignViewerScreenState extends State<SignViewerScreen> {
  late final PageController _pageController;
  late int _currentIndex;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.labels.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        _goTo(_currentIndex - 1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight:
        _goTo(_currentIndex + 1);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cameraBackdrop,
      body: SafeArea(
        child: Focus(
          autofocus: true,
          focusNode: _focusNode,
          onKeyEvent: _handleKey,
          child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.labels.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (context, i) => Center(
                child: Image.asset(
                  'assets/images/signs/${widget.labels[i]}.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.front_hand_rounded,
                    color: AppColors.darkPrimary,
                    size: 96,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 4,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    displayLabelForSign(widget.labels[_currentIndex]),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
