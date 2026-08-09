import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/captured_frame.dart';
import '../../widgets/confidence_bar.dart';

/// Full-screen, pinch-to-zoom view of a captured frame, with prev/next
/// navigation across the rest of [frames] (swipe, or the overlaid chevron
/// buttons) and a caption card showing the recognized letter and
/// confidence for whichever frame is currently shown.
class CapturedFrameViewerScreen extends StatefulWidget {
  final List<CapturedFrame> frames;
  final int initialIndex;

  const CapturedFrameViewerScreen({
    super.key,
    required this.frames,
    required this.initialIndex,
  });

  /// Matches the fade transition used by AppRoutes.generateRoute elsewhere
  /// in the app, so this contextual push feels like the rest of navigation.
  static Route<void> route(List<CapturedFrame> frames, int initialIndex) {
    return PageRouteBuilder(
      pageBuilder: (_, _, _) => CapturedFrameViewerScreen(
        frames: frames,
        initialIndex: initialIndex,
      ),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 250),
    );
  }

  @override
  State<CapturedFrameViewerScreen> createState() =>
      _CapturedFrameViewerScreenState();
}

class _CapturedFrameViewerScreenState
    extends State<CapturedFrameViewerScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final frame = widget.frames[_currentIndex];
    final color = ConfidenceBar.colorFor(context, frame.confidence);
    final hasPrev = _currentIndex > 0;
    final hasNext = _currentIndex < widget.frames.length - 1;

    return Scaffold(
      backgroundColor: AppColors.cameraBackdrop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: widget.frames.length > 1
            ? Text('${_currentIndex + 1} / ${widget.frames.length}')
            : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.frames.length,
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemBuilder: (context, i) => InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: Center(
                        child: Hero(
                          tag: widget.frames[i].timestamp,
                          child: Image.memory(widget.frames[i].imageBytes),
                        ),
                      ),
                    ),
                  ),
                  if (hasPrev)
                    Positioned(
                      left: 4,
                      child: _NavChevron(
                        icon: Icons.chevron_left_rounded,
                        onPressed: () => _goTo(_currentIndex - 1),
                      ),
                    ),
                  if (hasNext)
                    Positioned(
                      right: 4,
                      child: _NavChevron(
                        icon: Icons.chevron_right_rounded,
                        onPressed: () => _goTo(_currentIndex + 1),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Text(
                              frame.letter,
                              maxLines: 1,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: color,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recognized Sign',
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              frame.letter,
                              style: theme.textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ConfidenceBar(confidence: frame.confidence),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavChevron extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _NavChevron({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 28),
        onPressed: onPressed,
      ),
    );
  }
}
