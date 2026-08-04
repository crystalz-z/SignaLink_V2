import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/captured_frame.dart';
import '../../widgets/confidence_bar.dart';

/// Full-screen, pinch-to-zoom view of a single captured frame, with a
/// caption card showing the recognized letter and confidence.
class CapturedFrameViewerScreen extends StatelessWidget {
  final CapturedFrame frame;

  const CapturedFrameViewerScreen({super.key, required this.frame});

  /// Matches the fade transition used by AppRoutes.generateRoute elsewhere
  /// in the app, so this contextual push feels like the rest of navigation.
  static Route<void> route(CapturedFrame frame) {
    return PageRouteBuilder(
      pageBuilder: (_, _, _) => CapturedFrameViewerScreen(frame: frame),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 250),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = ConfidenceBar.colorFor(context, frame.confidence);

    return Scaffold(
      backgroundColor: AppColors.cameraBackdrop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Hero(
                    tag: frame.timestamp,
                    child: Image.memory(frame.imageBytes),
                  ),
                ),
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
