import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/checklist_step.dart';

const _steps = [
  'Checking permissions',
  'Loading TFLite model',
  'Initializing camera feed',
  'Starting inference engine',
];

class LoadingAiScreen extends StatefulWidget {
  const LoadingAiScreen({super.key});

  @override
  State<LoadingAiScreen> createState() => _LoadingAiScreenState();
}

class _LoadingAiScreenState extends State<LoadingAiScreen>
    with TickerProviderStateMixin {
  late final AnimationController _progressController;
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();

    // This screen's checklist shows "Checking permissions" as its first
    // step, but that's purely cosmetic (a fixed-time animation). Camera
    // permission is never requested here — this screen is only ever
    // reached after the Camera Permission screen has already confirmed it
    // granted (see camera_permission_screen.dart), so there's nothing left
    // to check; requesting it again here was the source of a double OS
    // permission dialog.
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _progressController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 3200),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            Future.delayed(const Duration(milliseconds: 250), () {
              if (!mounted) return;
              Navigator.of(context).pushReplacementNamed(
                AppRoutes.recognition,
              );
            });
          }
        });

    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  ChecklistStepStatus _statusFor(int stepIndex, double progress) {
    final stepStart = stepIndex / _steps.length;
    final stepEnd = (stepIndex + 1) / _steps.length;
    if (progress >= stepEnd) return ChecklistStepStatus.done;
    if (progress >= stepStart) return ChecklistStepStatus.active;
    return ChecklistStepStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: AnimatedBuilder(
            animation: _progressController,
            builder: (context, _) {
              final progress = _progressController.value;
              final percent = (progress * 100).round();

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 140,
                          height: 140,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 6,
                            backgroundColor: theme.dividerColor,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colorScheme.primary,
                            ),
                          ),
                        ),
                        RotationTransition(
                          turns: _spinController,
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.memory_rounded,
                              color: colorScheme.primary,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Preparing SignaLink',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Setting up the on-device AI engine…',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: List.generate(_steps.length, (i) {
                        return ChecklistStep(
                          label: _steps[i],
                          status: _statusFor(i, progress),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 24),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: theme.dividerColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('$percent%', style: theme.textTheme.titleMedium),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
