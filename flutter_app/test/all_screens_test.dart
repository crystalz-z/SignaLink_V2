import 'package:flutter/material.dart';
import 'package:flutter_app/core/routes/app_routes.dart';
import 'package:flutter_app/core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Smoke-tests every named route in isolation to confirm each of the 14
/// screens builds and renders without throwing, without needing a live
/// camera/device to click through the app manually.
void main() {
  final routesToTest = <String, Object?>{
    AppRoutes.splash: null,
    AppRoutes.cameraPermission: null,
    AppRoutes.home: null,
    AppRoutes.loadingAi: null,
    AppRoutes.recognition: null,
    AppRoutes.recognitionSuccess: {'letter': 'A', 'confidence': 0.92},
    AppRoutes.history: null,
    AppRoutes.settings: null,
    AppRoutes.about: null,
    AppRoutes.help: null,
    AppRoutes.modelInfo: null,
    AppRoutes.profile: null,
    AppRoutes.userGuide: null,
    AppRoutes.learnSigns: null,
  };

  for (final entry in routesToTest.entries) {
    testWidgets('route ${entry.key} builds without throwing', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            onGenerateRoute: AppRoutes.generateRoute,
            initialRoute: entry.key,
            onGenerateInitialRoutes: (initialRoute) => [
              AppRoutes.generateRoute(
                RouteSettings(name: initialRoute, arguments: entry.value),
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      // Flush the one-shot timer owned by Loading AI (3.2s progress
      // animation + 250ms post-completion delay) so it doesn't leak past
      // this test as a "pending timer" failure.
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
