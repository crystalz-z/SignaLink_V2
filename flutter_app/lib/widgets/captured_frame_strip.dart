import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/captured_frame.dart';
import '../providers/captured_frames_provider.dart';
import '../screens/recognition/captured_frame_viewer_screen.dart';

/// Horizontally scrollable gallery of frames captured during live
/// Recognition, each labeled with the letter it was recognized as. Tapping
/// one opens the full-screen zoomed viewer with prev/next navigation
/// across the rest of [frames]; the small "x" badge removes that one frame
/// immediately without opening the viewer.
class CapturedFrameStrip extends ConsumerStatefulWidget {
  final List<CapturedFrame> frames;

  const CapturedFrameStrip({super.key, required this.frames});

  @override
  ConsumerState<CapturedFrameStrip> createState() => _CapturedFrameStripState();
}

class _CapturedFrameStripState extends ConsumerState<CapturedFrameStrip> {
  // A Scrollbar with thumbVisibility needs its own persistent controller
  // attached to the same scrollable — one created fresh per build() (as a
  // local variable would be, if this stayed a StatelessWidget) loses its
  // attachment/position across rebuilds, which is why this is a
  // StatefulWidget rather than the plain StatelessWidget it used to be.
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Exact sum of each item's contents (see itemBuilder below): 80px
  // thumbnail + 4px gap + 16px single-line label.
  static const _itemContentHeight = 80.0 + 4.0 + 16.0;
  // Reserved below the items for the Scrollbar's thumb (thumbVisibility:
  // true draws it inside this same cross-axis space).
  static const _scrollbarGap = 10.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      // Must be _itemContentHeight + _scrollbarGap, not just
      // _itemContentHeight: for a horizontal ListView, EdgeInsets.only
      // (bottom: ...) padding is cross-axis padding, so it shrinks the
      // room available to children instead of adding to the outer box's
      // height. Sizing this box to exactly the item height (as before)
      // meant the padding then stole 10px of that from every item,
      // overflowing each one by that same 10px — visible as a repeated
      // "BOTTOM OVERFLOWED" banner, once per thumbnail. The outer box now
      // accounts for both the content and the padding explicitly rather
      // than assuming they fit inside a single guessed constant.
      height: _itemContentHeight + _scrollbarGap,
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: ListView.builder(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: _scrollbarGap),
          itemCount: widget.frames.length,
          itemBuilder: (context, index) {
            final frame = widget.frames[index];
            return Padding(
              padding: EdgeInsets.only(
                right: index == widget.frames.length - 1 ? 0 : 10,
              ),
              child: SizedBox(
                width: 84,
                height: _itemContentHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).push(
                        CapturedFrameViewerScreen.route(widget.frames, index),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 16,
                            child: Text(
                              frame.letter,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -6,
                      right: -6,
                      child: GestureDetector(
                        onTap: () => ref
                            .read(capturedFramesProvider.notifier)
                            .remove(frame),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
