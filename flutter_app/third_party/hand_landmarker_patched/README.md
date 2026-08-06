# Hand Landmarker Plugin (SignaLink vendored copy — patched)

This is a vendored copy of [hand_landmarker 2.2.0](https://github.com/IoT-gamer/hand_landmarker)
(as published on pub.dev), used for on-device MediaPipe hand-landmark
detection on Android. See
[mediapipe_service.dart](../../lib/services/mediapipe_service.dart) for how
it's used.

`test/`, `example/`, `analysis_options.yaml`, and `jnigen.yaml` were dropped
since they aren't needed for a path dependency; only `pubspec.yaml`, `lib/`,
and `android/` (including the bundled `hand_landmarker.task` model asset)
are kept.

## The patch

`android/src/main/kotlin/io/github/iot_gamer/hand_landmarker/MyHandLandmarker.kt`'s
`detectFromYuv()` decoded the camera frame into a `Bitmap` at its raw,
unrotated sensor dimensions, then passed the camera's `sensorOrientation`
straight into `ImageProcessingOptions.setRotationDegrees()`, expecting
MediaPipe to reorient the image internally. In practice this did not
produce correctly-oriented results: landmarks came back rotated relative to
the actual upright hand position (confirmed both by direct observation via
SignaLink's debug landmark overlay, and by diffing against Google's own
official Android reference sample for HandLandmarker,
[`HandLandmarkerHelper.kt`](https://github.com/google-ai-edge/mediapipe-samples/blob/main/examples/hand_landmarker/android/app/src/main/java/com/google/mediapipe/examples/handlandmarker/HandLandmarkerHelper.kt),
which never uses `ImageProcessingOptions.setRotationDegrees()` for this —
it always physically pre-rotates the bitmap via `Matrix`/
`Bitmap.createBitmap(..., matrix, true)` before ever building the `MPImage`).

The patch changes `detectFromYuv()` to do the same: physically rotate the
decoded bitmap to upright via `Matrix().postRotate(rotation)` +
`Bitmap.createBitmap(...)` before building the `MPImage`, and drops
`setRotationDegrees()` entirely (there's nothing left to rotate once the
bitmap itself is already upright). Confirmed still present, unfixed, in
`hand_landmarker` 3.0.1 (checked directly against that version's source on
GitHub) — upgrading would not have resolved this, and would have added its
own integration cost (3.0.0 removed the synchronous `detect()` method
entirely in favor of `LIVE_STREAM` mode + `detectAsync()`, and bumped its
`camera` constraint to `^0.12.0+1`, which is what caused this project to
pin `hand_landmarker: 2.2.0` in the first place — see pubspec.yaml).

No other changes were made to the plugin.
