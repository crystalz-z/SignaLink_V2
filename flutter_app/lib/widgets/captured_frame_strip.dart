import 'package:flutter/material.dart';
import '../models/captured_frame.dart';
import '../screens/recognition/captured_frame_viewer_screen.dart';

/// Horizontally scrollable gallery of frames captured during live
/// Recognition, each labeled with the letter it was recognized as. Tapping
/// one opens the full-screen zoomed viewer.
class CapturedFrameStrip extends StatelessWidget {
  final List<CapturedFrame> frames;

  const CapturedFrameStrip({super.key, required this.frames});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: frames.length,
        itemBuilder: (context, index) {
          final frame = frames[index];
          return Padding(
            padding: EdgeInsets.only(right: index == frames.length - 1 ? 0 : 10),
            child: SizedBox(
              width: 80,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(
                  context,
                ).push(CapturedFrameViewerScreen.route(frame)),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 80,
                        height: 80,
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        child: Image.memory(
                          frame.imageBytes,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      frame.letter,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
