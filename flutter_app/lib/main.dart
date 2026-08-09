import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'providers/shared_preferences_provider.dart';

/// Box names for local persistence (see providers/history_provider.dart,
/// providers/settings_provider.dart, providers/theme_provider.dart,
/// providers/letter_capture_log_provider.dart, providers/auth_provider.dart).
/// Hive is pure Dart — no platform channels — so this works identically on
/// Android and Windows via path_provider's app-documents directory on both.
///
/// Boxes are opened once, up front, so provider `build()` methods can read
/// them synchronously afterward instead of every provider managing its own
/// async init.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Future.wait([
    Hive.openBox('history'),
    Hive.openBox('settings'),
    Hive.openBox('letter_captures'),
    // Local accounts (userId -> {userId, name, email, passwordHash,
    // avatarPath}) — see providers/auth_provider.dart. 'email' doubles as
    // a flexible login identifier: a real email address or a bare
    // username.
    Hive.openBox('users'),
  ]);
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const SignaLinkApp(),
    ),
  );
}
