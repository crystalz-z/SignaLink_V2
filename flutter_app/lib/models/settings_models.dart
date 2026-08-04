/// Camera resolution preset, set from the Settings screen.
enum CameraQuality {
  sd,
  hd,
  fhd;

  String get label => switch (this) {
    CameraQuality.sd => 'SD',
    CameraQuality.hd => 'HD',
    CameraQuality.fhd => 'FHD',
  };
}

/// Recognition confidence sensitivity, set from the Settings screen.
enum Sensitivity {
  low,
  medium,
  high;

  String get label => switch (this) {
    Sensitivity.low => 'Low',
    Sensitivity.medium => 'Medium',
    Sensitivity.high => 'High',
  };

  /// Minimum confidence the Recognition screen's capture gate requires
  /// before a prediction can start (and eventually complete) its sustained
  /// hold — higher sensitivity means a stricter, more confident bar.
  double get confidenceThreshold => switch (this) {
    Sensitivity.low => 0.70,
    Sensitivity.medium => 0.90,
    Sensitivity.high => 0.95,
  };
}

/// Preferred sign language, set from the Profile screen.
enum SignLanguage {
  asl,
  bsl;

  String get label => switch (this) {
    SignLanguage.asl => 'ASL',
    SignLanguage.bsl => 'BSL',
  };
}
