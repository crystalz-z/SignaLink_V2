import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings_models.dart';

class SettingsState {
  final CameraQuality cameraQuality;
  final Sensitivity sensitivity;
  final bool offlineMode;

  const SettingsState({
    this.cameraQuality = CameraQuality.hd,
    this.sensitivity = Sensitivity.medium,
    this.offlineMode = true,
  });

  SettingsState copyWith({
    CameraQuality? cameraQuality,
    Sensitivity? sensitivity,
    bool? offlineMode,
  }) {
    return SettingsState(
      cameraQuality: cameraQuality ?? this.cameraQuality,
      sensitivity: sensitivity ?? this.sensitivity,
      offlineMode: offlineMode ?? this.offlineMode,
    );
  }
}

/// Holds camera quality, recognition sensitivity, and the offline-mode
/// toggle surfaced on the Settings screen.
class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void setCameraQuality(CameraQuality quality) {
    state = state.copyWith(cameraQuality: quality);
  }

  void setSensitivity(Sensitivity sensitivity) {
    state = state.copyWith(sensitivity: sensitivity);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
