import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/settings_models.dart';

class SettingsState {
  final CameraQuality cameraQuality;
  final Sensitivity sensitivity;

  const SettingsState({
    this.cameraQuality = CameraQuality.sd,
    this.sensitivity = Sensitivity.medium,
  });

  SettingsState copyWith({
    CameraQuality? cameraQuality,
    Sensitivity? sensitivity,
  }) {
    return SettingsState(
      cameraQuality: cameraQuality ?? this.cameraQuality,
      sensitivity: sensitivity ?? this.sensitivity,
    );
  }
}

/// Holds camera quality and recognition sensitivity, surfaced on the
/// Settings screen. Persisted to the 'settings' Hive box (opened in
/// main.dart) so choices survive app restarts.
class SettingsNotifier extends Notifier<SettingsState> {
  Box get _box => Hive.box('settings');

  @override
  SettingsState build() {
    final cameraQualityName = _box.get('cameraQuality') as String?;
    final sensitivityName = _box.get('sensitivity') as String?;
    return SettingsState(
      cameraQuality: cameraQualityName != null
          ? CameraQuality.values.byName(cameraQualityName)
          : CameraQuality.sd,
      sensitivity: sensitivityName != null
          ? Sensitivity.values.byName(sensitivityName)
          : Sensitivity.medium,
    );
  }

  void setCameraQuality(CameraQuality quality) {
    _box.put('cameraQuality', quality.name);
    state = state.copyWith(cameraQuality: quality);
  }

  void setSensitivity(Sensitivity sensitivity) {
    _box.put('sensitivity', sensitivity.name);
    state = state.copyWith(sensitivity: sensitivity);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
