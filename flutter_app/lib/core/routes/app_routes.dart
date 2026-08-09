import 'package:flutter/material.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/auth_screen.dart';
import '../../screens/camera_permission/camera_permission_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/loading_ai/loading_ai_screen.dart';
import '../../screens/recognition/recognition_screen.dart';
import '../../screens/recognition_success/recognition_success_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/about/about_screen.dart';
import '../../screens/help/help_screen.dart';
import '../../screens/model_info/model_info_screen.dart';
import '../../screens/learn_signs/learn_signs_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/user_guide/user_guide_screen.dart';

/// Central place for route name strings. Never hardcode a route string
/// in a screen — reference AppRoutes.xxx so renames stay one-line changes.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String cameraPermission = '/camera-permission';
  static const String home = '/home';
  static const String auth = '/auth';
  static const String loadingAi = '/loading-ai';
  static const String recognition = '/recognition';
  static const String recognitionSuccess = '/recognition-success';
  static const String history = '/history';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String help = '/help';
  static const String modelInfo = '/model-info';
  static const String profile = '/profile';
  static const String userGuide = '/user-guide';
  static const String learnSigns = '/learn-signs';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fade(const SplashScreen());
      case cameraPermission:
        return _fade(const CameraPermissionScreen());
      case home:
        return _fade(const HomeScreen());
      case auth:
        return _fade(const AuthScreen());
      case loadingAi:
        return _fade(const LoadingAiScreen());
      case recognition:
        return _fade(const RecognitionScreen());
      case recognitionSuccess:
        final args = settings.arguments as Map<String, dynamic>?;
        return _fade(
          RecognitionSuccessScreen(
            letter: args?['letter'] as String? ?? '?',
            confidence: args?['confidence'] as double? ?? 0,
          ),
        );
      case history:
        return _fade(const HistoryScreen());
      case AppRoutes.settings:
        return _fade(const SettingsScreen());
      case about:
        return _fade(const AboutScreen());
      case help:
        return _fade(const HelpScreen());
      case modelInfo:
        return _fade(const ModelInfoScreen());
      case profile:
        return _fade(const ProfileScreen());
      case userGuide:
        return _fade(const UserGuideScreen());
      case learnSigns:
        return _fade(const LearnSignsScreen());
      default:
        return _fade(
          Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }

  static Route<dynamic> _fade(Widget child) {
    return PageRouteBuilder(
      pageBuilder: (_, _, _) => child,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 250),
    );
  }
}
