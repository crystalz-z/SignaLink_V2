import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'providers/theme_provider.dart';

/// Flutter's default MaterialScrollBehavior applies a "stretch" overscroll
/// effect on Android (and glow on Fuchsia) that visually distorts card
/// layouts when a list is scrolled past its bounds. Disabling the indicator
/// keeps native platform fling/bounce physics intact while giving every
/// platform — Android, iOS, and Windows/desktop — the same clean, no-stretch
/// scroll feel.
class _AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class SignaLinkApp extends ConsumerWidget {
  const SignaLinkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'SignaLink',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      scrollBehavior: _AppScrollBehavior(),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
