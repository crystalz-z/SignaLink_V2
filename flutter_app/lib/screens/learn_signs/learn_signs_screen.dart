// TODO: Add hand-sign illustration images to assets/images/signs/
// Naming: A.png, B.png, ... Z.png, del.png, nothing.png, space.png
// Until images are added, the grid shows icon placeholders.
// Image size recommendation: 200x220px, transparent background.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/theme/app_colors.dart';

const _labelsAsset = 'assets/model/class_indices.json';

String _displayLabel(String label) {
  switch (label) {
    case 'del':
      return 'DELETE';
    case 'nothing':
      return 'NOTHING/IDLE';
    case 'space':
      return 'SPACE';
    default:
      return label.toUpperCase();
  }
}

/// A reference grid of every sign the on-device model recognizes. The list
/// is read from assets/model/class_indices.json at runtime — the same
/// source of truth TFLiteService uses for label mapping — rather than
/// hardcoded, so it can never drift out of sync with the actual trained
/// model.
class LearnSignsScreen extends StatefulWidget {
  const LearnSignsScreen({super.key});

  @override
  State<LearnSignsScreen> createState() => _LearnSignsScreenState();
}

class _LearnSignsScreenState extends State<LearnSignsScreen> {
  List<String>? _labels;

  @override
  void initState() {
    super.initState();
    _loadLabels();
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

  @override
  Widget build(BuildContext context) {
    final labels = _labels;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;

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
      body: labels == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.darkPrimary),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: labels.length,
              itemBuilder: (context, index) => _SignCard(label: labels[index]),
            ),
    );
  }
}

class _SignCard extends StatelessWidget {
  final String label;

  const _SignCard({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.darkCard : AppColors.lightCard;
    final iconContainer =
        isDark ? AppColors.darkIconContainer : AppColors.lightIconContainer;
    final textPrimary = isDark ? Colors.white : AppColors.lightTextPrimary;

    return Card(
      color: card,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 90,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(
                'assets/images/signs/$label.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.front_hand_rounded,
                      color: AppColors.darkPrimary,
                      size: 32,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(color: textPrimary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _displayLabel(label),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
