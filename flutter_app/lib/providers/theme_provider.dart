import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

/// Holds the app's current ThemeMode. Defaults to system, so it respects
/// whatever the device is set to until the user overrides it in Settings.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
