// Hand-sign reference images live in assets/images/signs/
// Naming: A.png, B.png, ... Z.png, del.png, space.png (28 files total,
// matching landmark_labels.json's 28 classes exactly — no "nothing" class,
// since the landmark model has none; see mediapipe_service.dart).

import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/theme/app_colors.dart';
import 'sign_viewer_screen.dart';

const _labelsAsset = 'assets/model/landmark_labels.json';

String displayLabelForSign(String label) {
  switch (label) {
    case 'del':
      return 'DELETE';
    case 'space':
      return 'SPACE';
    default:
      return label.toUpperCase();
  }
}

/// A reference grid of every sign the on-device landmark model recognizes.
/// The list is read from assets/model/landmark_labels.json at runtime — the
/// same source of truth LandmarkTFLiteService uses for label mapping —
/// rather than hardcoded, so it can never drift out of sync with the actual
/// trained model.
class LearnSignsScreen extends StatefulWidget {
  const LearnSignsScreen({super.key});

  @override
  State<LearnSignsScreen> createState() => _LearnSignsScreenState();
}

class _LearnSignsScreenState extends State<LearnSignsScreen> {
  List<String>? _labels;
  final _searchController = TextEditingController();
  String _query = '';
  int _carouselIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadLabels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLabels() async {
    final raw = await rootBundle.loadString(_labelsAsset);
    final classIndices = json.decode(raw) as Map<String, dynamic>;
    final labels = List<String>.filled(classIndices.length, '');
    classIndices.forEach((label, index) {
      labels[(index as num).toInt()] = label;
    });
    if (!mounted) return;
    setState(() => _labels = labels);
  }

  /// Matches by the display label (e.g. typing "del" or "space" matches
  /// those entries, typing a letter matches that letter) rather than the
  /// raw asset key, so the search box behaves the way its hint text reads.
  List<String> _filtered(List<String> labels) {
    if (_query.isEmpty) return labels;
    return labels
        .where((l) => displayLabelForSign(l).toLowerCase().contains(_query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final labels = _labels;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;

    final filtered = labels == null ? null : _filtered(labels);
    // Search results can shrink the list out from under whatever index the
    // Windows carousel was sitting on.
    if (filtered != null && _carouselIndex >= filtered.length) {
      _carouselIndex = 0;
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        title: Text(
          'Learn Signs',
          style: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      body: labels == null || filtered == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.darkPrimary),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() {
                      _query = value.trim().toLowerCase();
                      _carouselIndex = 0;
                    }),
                    decoration: InputDecoration(
                      hintText: 'Search letters, "Del", "Space"…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'No signs match "$_query"',
                            style: TextStyle(color: textPrimary),
                          ),
                        )
                      : Platform.isWindows
                      ? _WindowsCarousel(
                          labels: filtered,
                          index: _carouselIndex,
                          onIndexChanged: (i) =>
                              setState(() => _carouselIndex = i),
                        )
                      : _MobileGrid(labels: filtered),
                ),
              ],
            ),
    );
  }
}

/// Phone/tablet layout — the original 2-column grid.
class _MobileGrid extends StatelessWidget {
  final List<String> labels;

  const _MobileGrid({required this.labels});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: labels.length,
      itemBuilder: (context, index) => _SignCard(
        label: labels[index],
        onTap: () =>
            Navigator.of(context).push(SignViewerScreen.route(labels, index)),
      ),
    );
  }
}

/// Windows layout — a single compact, capped-width card with Previous/Next
/// buttons either side, rather than the mobile grid stretched across a
/// wide desktop window (which read as two oversized cards).
class _WindowsCarousel extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onIndexChanged;

  const _WindowsCarousel({
    required this.labels,
    required this.index,
    required this.onIndexChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;
    final hasPrev = index > 0;
    final hasNext = index < labels.length - 1;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 280,
                height: 280,
                child: _SignCard(
                  label: labels[index],
                  onTap: () => Navigator.of(context).push(
                    SignViewerScreen.route(labels, index),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: hasPrev ? () => onIndexChanged(index - 1) : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'Previous',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '${index + 1} / ${labels.length}',
                      style: TextStyle(color: textPrimary, fontSize: 13),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: hasNext ? () => onIndexChanged(index + 1) : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'Next',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignCard extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SignCard({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final iconContainer =
        isDark ? AppColors.darkIconContainer : AppColors.lightIconContainer;

    return Card(
      color: card,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Center(
        // Image fills 85% of the card, centered, rather than sharing the
        // card with a separate label area below it — the label is now an
        // overlay on the image itself (see the gradient scrim Positioned
        // at its bottom), poster-style.
        child: FractionallySizedBox(
          widthFactor: 0.85,
          heightFactor: 0.85,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: iconContainer,
                  // BoxFit.contain, not cover: the source images aren't a
                  // uniform aspect ratio (most are 1024x1024, but several —
                  // K, L, O, R, U, V, W — are tall 768x1376 portraits, and T
                  // is 292x496). cover crops to fill the card, so the
                  // taller ones got cropped much more aggressively and
                  // read as visibly zoomed in/enlarged next to the square
                  // ones. contain always shows the full illustration,
                  // letterboxed as needed, so every card reads consistently
                  // regardless of its source image's native proportions.
                  child: Image.asset(
                    'assets/images/signs/$label.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(
                        Icons.front_hand_rounded,
                        color: AppColors.darkPrimary,
                        size: 36,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Text(
                      displayLabelForSign(label),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
