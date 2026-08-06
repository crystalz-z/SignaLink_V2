import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

/// Holds the app's current ThemeMode. Defaults to system, so it respects
/// whatever the device is set to until the user overrides it in Settings.
/// Persisted to the 'settings' Hive box (opened in main.dart) so the choice
/// survives app restarts.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  Box get _box => Hive.box('settings');

  @override
  ThemeMode build() {
    final saved = _box.get('themeMode') as String?;
    return saved != null ? ThemeMode.values.byName(saved) : ThemeMode.system;
  }

  void setThemeMode(ThemeMode mode) {
    _box.put('themeMode', mode.name);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
