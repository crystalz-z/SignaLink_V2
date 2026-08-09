import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../models/settings_models.dart';

class SettingsState {
  final CameraQuality cameraQuality;
  final Sensitivity sensitivity;
  final bool mirrorCamera;
  final bool showLandmarkOverlay;
  final bool hapticFeedback;

  const SettingsState({
    this.cameraQuality = CameraQuality.sd,
    this.sensitivity = Sensitivity.medium,
    this.mirrorCamera = false,
    this.showLandmarkOverlay = true,
    this.hapticFeedback = true,
  });

  SettingsState copyWith({
    CameraQuality? cameraQuality,
    Sensitivity? sensitivity,
    bool? mirrorCamera,
    bool? showLandmarkOverlay,
    bool? hapticFeedback,
  }) {
    return SettingsState(
      cameraQuality: cameraQuality ?? this.cameraQuality,
      sensitivity: sensitivity ?? this.sensitivity,
      mirrorCamera: mirrorCamera ?? this.mirrorCamera,
      showLandmarkOverlay: showLandmarkOverlay ?? this.showLandmarkOverlay,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    );
  }
}

/// Holds camera quality, recognition sensitivity, and the Recognition
/// screen's mirror/landmark-overlay/haptic toggles, surfaced on the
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
      mirrorCamera: _box.get('mirrorCamera') as bool? ?? false,
      showLandmarkOverlay: _box.get('showLandmarkOverlay') as bool? ?? true,
      hapticFeedback: _box.get('hapticFeedback') as bool? ?? true,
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

  void setMirrorCamera(bool value) {
    _box.put('mirrorCamera', value);
    state = state.copyWith(mirrorCamera: value);
  }

  void setShowLandmarkOverlay(bool value) {
    _box.put('showLandmarkOverlay', value);
    state = state.copyWith(showLandmarkOverlay: value);
  }

  void setHapticFeedback(bool value) {
    _box.put('hapticFeedback', value);
    state = state.copyWith(hapticFeedback: value);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
