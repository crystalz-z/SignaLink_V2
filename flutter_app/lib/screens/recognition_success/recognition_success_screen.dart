import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/history_provider.dart';
import '../../providers/recognition_provider.dart';
import '../../widgets/confidence_bar.dart';

class RecognitionSuccessScreen extends ConsumerWidget {
  final String letter;
  final double confidence;

  const RecognitionSuccessScreen({
    super.key,
    required this.letter,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = ConfidenceBar.colorFor(context, confidence);

    void continueRecognition() {
      ref.read(recognitionProvider.notifier).reset();
      Navigator.of(context).pushReplacementNamed(AppRoutes.recognition);
    }

    void saveToHistory() {
      ref.read(historyProvider.notifier).add(letter, confidence);
      ref.read(recognitionProvider.notifier).reset();
      Navigator.of(context).pushReplacementNamed(AppRoutes.history);
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_rounded, color: color, size: 44),
              ),
              const SizedBox(height: 24),
              Text(
                'Match Confirmed',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'SignaLink recognized your sign',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              Container(
                width: 140,
                height: 140,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      letter,
                      maxLines: 1,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontSize: 72,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(confidence * 100).round()}% confidence',
                  style: theme.textTheme.titleMedium?.copyWith(color: color),
                ),
              ),
              const Spacer(flex: 3),
              ElevatedButton(
                onPressed: continueRecognition,
                child: const Text('Continue Recognition'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: saveToHistory,
                child: const Text('Save to History'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
