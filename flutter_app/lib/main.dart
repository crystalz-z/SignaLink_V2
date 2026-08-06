import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'app.dart';

/// Box names for local persistence (see providers/history_provider.dart,
/// providers/settings_provider.dart, providers/theme_provider.dart,
/// providers/letter_capture_log_provider.dart). Hive is pure Dart — no
/// platform channels — so this works identically on Android and Windows via
/// path_provider's app-documents directory on both.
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
  ]);
  runApp(const ProviderScope(child: SignaLinkApp()));
}
