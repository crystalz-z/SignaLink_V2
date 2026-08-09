import 'dart:math' as math;
import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

/// Windows' equivalent of mediapipe_service.dart: extracts a 63-float
/// wrist-normalized hand-landmark vector from a raw camera frame, for
/// landmark_tflite_service.dart to classify — the same two-stage shape as
/// Android's native MediaPipe pipeline, just reimplemented in pure
/// Dart/TFLite here since `hand_landmarker` has no Windows binding.
///
/// This replicates two real MediaPipe graphs by hand:
///   mediapipe/modules/palm_detection/palm_detection_cpu.pbtxt
///   mediapipe/modules/hand_landmark/hand_landmark_cpu.pbtxt
/// Every constant below was cross-checked against three independent
/// sources — the graph .pbtxt configs, the actual downloaded models'
/// tensor shapes (via `tf.lite.Interpreter` in Python), and Google's own
/// TFJS port (tensorflow/tfjs-models hand-pose-detection, src/tfjs/constants.ts)
/// — specifically because one field (`interpolated_scale_aspect_ratio`,
/// which defaults to 1.0 when absent from the .pbtxt, not 0/disabled as
/// its absence would suggest) silently changes the anchor count from 1008
/// to the required 2016 and would have gone unnoticed without that
/// cross-check. If prediction quality on Windows ever looks systematically
/// off, this file — not landmark_tflite_service.dart — is the first place
/// to re-audit against those sources.
class WindowsLandmarkService {
  static const palmModelAsset = 'assets/model/palm_detection_lite.tflite';
  static const handModelAsset = 'assets/model/hand_landmark_lite.tflite';

  static const _palmInputSize = 192;
  static const _handInputSize = 224;
  static const _numBoxes = 2016;
  static const _numCoords = 18; // 4 box + 7 keypoints * 2
  static const _numKeypoints = 7;
  static const _minScoreThresh = 0.5;
  static const _minSuppressionThreshold = 0.3; // IoU merge threshold
  static const _handPresenceThresh = 0.5;
  static const _normalizeZ = 0.4;
  // ROI expansion applied to the raw palm-detection box before landmark
  // cropping (RectTransformationCalculator: scale 2.6, shift_y -0.5,
  // square_long) — makes the crop cover the whole hand, not just the palm.
  static const _roiScale = 2.6;
  static const _roiShiftY = -0.5;

  late final List<_Anchor> _anchors = _generatePalmAnchors();

  Interpreter? _palmInterpreter;
  Interpreter? _handInterpreter;

  /// Raw RGB bytes (224x224x3, uint8) of the most recently built hand crop
  /// — a real byproduct of landmark extraction, reused by
  /// RecognitionRouter.buildCapturePreviewRgb for the captured-frame
  /// thumbnail gallery, the same way the CNN pipeline reuses its own
  /// preprocessing byproduct. Null until a hand has actually been cropped.
  Uint8List? lastCroppedRgb;

  bool get isReady => _palmInterpreter != null && _handInterpreter != null;

  /// Native pointer addresses of the two loaded interpreters — stable
  /// across isolates (they share process memory), so a background isolate
  /// can reattach to the exact same underlying interpreters via
  /// [loadFromInterpreters] instead of loading its own copies from assets.
  /// See windows_landmark_isolate.dart.
  int? get palmInterpreterAddress => _palmInterpreter?.address;
  int? get handInterpreterAddress => _handInterpreter?.address;

  Future<void> load() async {
    _palmInterpreter = await Interpreter.fromAsset(palmModelAsset);
    _handInterpreter = await Interpreter.fromAsset(handModelAsset);
  }

  /// Alternative to [load] for use inside a background isolate that
  /// already has reattached [Interpreter] instances (via
  /// `Interpreter.fromAddress`) rather than being able to load fresh ones
  /// from assets — `rootBundle` asset loading needs the Flutter binding,
  /// which a plain spawned isolate doesn't have. See
  /// windows_landmark_isolate.dart.
  void loadFromInterpreters(Interpreter palm, Interpreter hand) {
    _palmInterpreter = palm;
    _handInterpreter = hand;
  }

  /// Runs palm detection + hand landmark extraction on a raw RGBA frame
  /// (camera_windows_patched's FrameAvailabledEvent byte layout — R,G,B,A
  /// per pixel, matching frame_inference_isolate.dart's existing RGBA
  /// handling). Returns a 63-float wrist-relative-normalized landmark
  /// vector (same shape mediapipe_service.dart produces for
  /// landmark_tflite_service.dart), or null if no hand was found — either
  /// no palm detected above threshold, or the landmark model's own
  /// hand-presence gate failed.
  /// Deliberately does not mirror or otherwise flip coordinates — see
  /// mediapipe_service.dart's `extractLandmarks` doc comment for why (an
  /// earlier session's mirror + handedness-canonicalization flip broke
  /// "del" classification).
  List<double>? extractLandmarks(
    Uint8List rgba,
    int frameWidth,
    int frameHeight,
  ) {
    final palmInterpreter = _palmInterpreter;
    final handInterpreter = _handInterpreter;
    if (palmInterpreter == null || handInterpreter == null) return null;

    // ---- Stage A: palm detection ----
    // The palm detector always runs on a *square* crop of the full frame:
    // expand the frame to a centered square (matching
    // ImageToTensorCalculator's keep_aspect_ratio=true letterboxing) rather
    // than distorting the aspect ratio.
    final palmRoi = _squareRoiForFullFrame(frameWidth, frameHeight);
    final palmTensor = _warpToTensor(
      rgba: rgba,
      frameWidth: frameWidth,
      frameHeight: frameHeight,
      roi: palmRoi,
      outSize: _palmInputSize,
    );
    palmInterpreter.getInputTensor(0).setTo(palmTensor);
    palmInterpreter.invoke();

    final rawBoxes = _readFloats(palmInterpreter.getOutputTensor(0)); // [2016*18]
    final rawScores = _readFloats(palmInterpreter.getOutputTensor(1)); // [2016]

    final detection = _bestPalmDetection(rawBoxes, rawScores);
    if (detection == null) return null;

    // Unproject the detection's box + keypoints from the (padded, square)
    // palm-detector tensor space back into the original frame's own
    // normalized [0,1] space — the same rotated-rect math MediaPipe's
    // LandmarkProjectionCalculator uses, which is mathematically
    // equivalent to DetectionLetterboxRemovalCalculator's specialized
    // formula for the axis-aligned (rotation 0) case this ROI always is.
    final xminF = _unprojectX(detection.xmin, detection.ymin, palmRoi);
    final yminF = _unprojectY(detection.xmin, detection.ymin, palmRoi);
    final xmaxF = _unprojectX(detection.xmax, detection.ymax, palmRoi);
    final ymaxF = _unprojectY(detection.xmax, detection.ymax, palmRoi);
    final keypointsF = <_Point>[
      for (final kp in detection.keypoints)
        _Point(_unprojectX(kp.x, kp.y, palmRoi), _unprojectY(kp.x, kp.y, palmRoi)),
    ];

    // ---- Detection -> hand ROI (DetectionsToRectsCalculator +
    // RectTransformationCalculator) ----
    // Rect from bounding box (frame-normalized).
    var roiXCenter = (xminF + xmaxF) / 2;
    var roiYCenter = (yminF + ymaxF) / 2;
    var roiWidth = xmaxF - xminF;
    var roiHeight = ymaxF - yminF;

    // Rotation: angle of the wrist(0) -> middle-finger-MCP(2) vector,
    // targeted to 90 degrees, computed in pixel space.
    final wrist = keypointsF[0];
    final midMcp = keypointsF[2];
    final x0 = wrist.x * frameWidth, y0 = wrist.y * frameHeight;
    final x1 = midMcp.x * frameWidth, y1 = midMcp.y * frameHeight;
    final rotation = _normalizeRadians(
      math.pi / 2 - math.atan2(-(y1 - y0), x1 - x0),
    );

    // RectTransformationCalculator: shift along the rotated axis, square to
    // the longer side (in pixel terms), then scale up to cover the hand.
    if (rotation == 0) {
      roiYCenter += roiHeight * _roiShiftY;
    } else {
      final xShift =
          (frameWidth * roiWidth * 0 * math.cos(rotation) -
              frameHeight * roiHeight * _roiShiftY * math.sin(rotation)) /
          frameWidth;
      final yShift =
          (frameWidth * roiWidth * 0 * math.sin(rotation) +
              frameHeight * roiHeight * _roiShiftY * math.cos(rotation)) /
          frameHeight;
      roiXCenter += xShift;
      roiYCenter += yShift;
    }
    final longSidePx = math.max(roiWidth * frameWidth, roiHeight * frameHeight);
    roiWidth = longSidePx / frameWidth * _roiScale;
    roiHeight = longSidePx / frameHeight * _roiScale;

    final handRoi = _RotatedRect(
      xCenter: roiXCenter,
      yCenter: roiYCenter,
      width: roiWidth,
      height: roiHeight,
      rotation: rotation,
    );

    // ---- Stage B: hand landmark model ----
    final handTensor = _warpToTensor(
      rgba: rgba,
      frameWidth: frameWidth,
      frameHeight: frameHeight,
      roi: handRoi,
      outSize: _handInputSize,
    );
    lastCroppedRgb = _floatTensorToRgbBytes(handTensor, _handInputSize);

    handInterpreter.getInputTensor(0).setTo(handTensor);
    handInterpreter.invoke();

    // Output order matches hand_landmark_cpu.pbtxt's SplitTensorVectorCalculator
    // ranges (0:landmarks, 1:hand_flag, 2:handedness, 3:world_landmarks) —
    // positional, not by tensor name (the exported op names differ between
    // model builds, confirmed while cross-checking this against TFJS).
    final handPresence = _readFloats(handInterpreter.getOutputTensor(1))[0];
    if (handPresence < _handPresenceThresh) return null;

    final rawLandmarks = _readFloats(handInterpreter.getOutputTensor(0)); // [63]
    final landmarks = <_Point3>[];
    for (var i = 0; i < 21; i++) {
      final lx = rawLandmarks[i * 3] / _handInputSize;
      final ly = rawLandmarks[i * 3 + 1] / _handInputSize;
      final lz = (rawLandmarks[i * 3 + 2] / _handInputSize) / _normalizeZ;
      final fx = _unprojectX(lx, ly, handRoi);
      final fy = _unprojectY(lx, ly, handRoi);
      final fz = lz * handRoi.width; // Z scaled as X, per LandmarkProjectionCalculator.
      landmarks.add(_Point3(fx, fy, fz));
    }

    // ---- Wrist-relative normalization ----
    // MUST match mediapipe_service.dart's _normalize exactly: subtract the
    // wrist (landmark 0) from every point, flattened as [x0,y0,z0,x1,...].
    // No flip applied — raw landmark coordinates as extracted.
    final wristPoint = landmarks[0];
    final out = List<double>.filled(21 * 3, 0.0);
    for (var i = 0; i < landmarks.length; i++) {
      out[i * 3] = landmarks[i].x - wristPoint.x;
      out[i * 3 + 1] = landmarks[i].y - wristPoint.y;
      out[i * 3 + 2] = landmarks[i].z - wristPoint.z;
    }
    return out;
  }

  void dispose() {
    _palmInterpreter?.close();
    _palmInterpreter = null;
    _handInterpreter?.close();
    _handInterpreter = null;
  }

  // ---------------------------------------------------------------------
  // Palm detection decode
  // ---------------------------------------------------------------------

  /// Decodes all 2016 anchor boxes, filters by score, and merges the
  /// highest-scoring cluster via score-weighted averaging (a single-object
  /// simplification of NonMaxSuppressionCalculator's WEIGHTED algorithm —
  /// justified since this app only ever tracks one hand, matching
  /// Android's `numHands: 1`, so only the top detection cluster is ever
  /// needed, not full multi-object suppression).
  _Detection? _bestPalmDetection(Float32List rawBoxes, Float32List rawScores) {
    final candidates = <_Detection>[];
    for (var i = 0; i < _numBoxes; i++) {
      final clipped = rawScores[i].clamp(-100.0, 100.0);
      final score = 1.0 / (1.0 + math.exp(-clipped));
      if (score < _minScoreThresh) continue;

      final anchor = _anchors[i];
      final boxOffset = i * _numCoords;
      // reverse_output_order=true -> box format XYWH.
      final rawX = rawBoxes[boxOffset];
      final rawY = rawBoxes[boxOffset + 1];
      final rawW = rawBoxes[boxOffset + 2];
      final rawH = rawBoxes[boxOffset + 3];

      final xCenter = rawX / _palmInputSize * anchor.w + anchor.x;
      final yCenter = rawY / _palmInputSize * anchor.h + anchor.y;
      final w = rawW / _palmInputSize * anchor.w;
      final h = rawH / _palmInputSize * anchor.h;

      final keypoints = <_Point>[];
      for (var k = 0; k < _numKeypoints; k++) {
        final offset = boxOffset + 4 + k * 2;
        final kpX = rawBoxes[offset] / _palmInputSize * anchor.w + anchor.x;
        final kpY = rawBoxes[offset + 1] / _palmInputSize * anchor.h + anchor.y;
        keypoints.add(_Point(kpX, kpY));
      }

      candidates.add(
        _Detection(
          score: score,
          xmin: xCenter - w / 2,
          ymin: yCenter - h / 2,
          xmax: xCenter + w / 2,
          ymax: yCenter + h / 2,
          keypoints: keypoints,
        ),
      );
    }
    if (candidates.isEmpty) return null;

    candidates.sort((a, b) => b.score.compareTo(a.score));
    final best = candidates.first;
    final cluster = [
      best,
      for (final c in candidates.skip(1))
        if (_iou(best, c) > _minSuppressionThreshold) c,
    ];
    if (cluster.length == 1) return best;

    // Score-weighted average of the cluster (WEIGHTED NMS algorithm).
    var totalScore = 0.0;
    var xmin = 0.0, ymin = 0.0, xmax = 0.0, ymax = 0.0;
    final kpX = List<double>.filled(_numKeypoints, 0);
    final kpY = List<double>.filled(_numKeypoints, 0);
    for (final d in cluster) {
      totalScore += d.score;
      xmin += d.xmin * d.score;
      ymin += d.ymin * d.score;
      xmax += d.xmax * d.score;
      ymax += d.ymax * d.score;
      for (var k = 0; k < _numKeypoints; k++) {
        kpX[k] += d.keypoints[k].x * d.score;
        kpY[k] += d.keypoints[k].y * d.score;
      }
    }
    return _Detection(
      score: best.score,
      xmin: xmin / totalScore,
      ymin: ymin / totalScore,
      xmax: xmax / totalScore,
      ymax: ymax / totalScore,
      keypoints: [
        for (var k = 0; k < _numKeypoints; k++)
          _Point(kpX[k] / totalScore, kpY[k] / totalScore),
      ],
    );
  }

  double _iou(_Detection a, _Detection b) {
    final ix0 = math.max(a.xmin, b.xmin);
    final iy0 = math.max(a.ymin, b.ymin);
    final ix1 = math.min(a.xmax, b.xmax);
    final iy1 = math.min(a.ymax, b.ymax);
    final iw = math.max(0.0, ix1 - ix0);
    final ih = math.max(0.0, iy1 - iy0);
    final intersection = iw * ih;
    final areaA = math.max(0.0, a.xmax - a.xmin) * math.max(0.0, a.ymax - a.ymin);
    final areaB = math.max(0.0, b.xmax - b.xmin) * math.max(0.0, b.ymax - b.ymin);
    final union = areaA + areaB - intersection;
    return union <= 0 ? 0 : intersection / union;
  }

  // ---------------------------------------------------------------------
  // SSD anchor generation — mediapipe/modules/palm_detection/palm_detection_cpu.pbtxt's
  // SsdAnchorsCalculatorOptions (num_layers:4, min_scale:0.1484375,
  // max_scale:0.75, input 192x192, strides:[8,16,16,16], aspect_ratios:[1.0],
  // fixed_anchor_size:true). interpolated_scale_aspect_ratio is NOT set in
  // the .pbtxt but defaults to 1.0 in the proto (confirmed via Google's
  // TFJS port, which spells it out explicitly) — without accounting for
  // that default, this generates 1008 anchors instead of the 2016 the
  // model actually expects.
  //
  // fixed_anchor_size means every anchor's own w/h is always 1.0
  // (normalized to the 192x192 tensor) regardless of the nominal
  // scale/aspect-ratio that determined how many anchors share each grid
  // cell — only anchor *count per cell* (2 for the stride-8 layer, 6 for
  // the merged stride-16 layer) and x/y position vary.
  // ---------------------------------------------------------------------
  static List<_Anchor> _generatePalmAnchors() {
    final anchors = <_Anchor>[];
    // Layer 0: stride 8 -> 24x24 grid, 2 anchors/cell (1 aspect_ratio entry
    // + 1 interpolated-scale entry).
    const grid0 = _palmInputSize ~/ 8; // 24
    for (var y = 0; y < grid0; y++) {
      for (var x = 0; x < grid0; x++) {
        for (var n = 0; n < 2; n++) {
          anchors.add(_Anchor((x + 0.5) / grid0, (y + 0.5) / grid0, 1.0, 1.0));
        }
      }
    }
    // Layers 1-3: stride 16 (merged, same stride) -> 12x12 grid, 6
    // anchors/cell (3 same-stride sub-layers x 2 entries each).
    const grid1 = _palmInputSize ~/ 16; // 12
    for (var y = 0; y < grid1; y++) {
      for (var x = 0; x < grid1; x++) {
        for (var n = 0; n < 6; n++) {
          anchors.add(_Anchor((x + 0.5) / grid1, (y + 0.5) / grid1, 1.0, 1.0));
        }
      }
    }
    assert(anchors.length == _numBoxes);
    return anchors;
  }

  // ---------------------------------------------------------------------
  // Rotated-rect <-> image warping, shared by both the palm-detector's
  // padded-square crop and the hand-landmark model's rotated hand crop.
  // ---------------------------------------------------------------------

  /// The full-frame ROI the palm detector's 192x192 input is warped from:
  /// the frame expanded to a centered square (PadRoi's effect in
  /// image_to_tensor_utils.cc for a 1:1 tensor), so the whole frame is
  /// visible with letterbox padding rather than a cropped/distorted view.
  static _RotatedRect _squareRoiForFullFrame(int frameWidth, int frameHeight) {
    final side = math.max(frameWidth, frameHeight).toDouble();
    return _RotatedRect(
      xCenter: 0.5,
      yCenter: 0.5,
      width: side / frameWidth,
      height: side / frameHeight,
      rotation: 0,
    );
  }

  /// Warps the region described by [roi] (normalized to the frame, may be
  /// rotated) into an `outSize` x `outSize` float32 RGB tensor normalized
  /// to [0,1] — the same rotated-crop-and-resize ImageToTensorCalculator
  /// performs, via bilinear sampling. Pixels sampled outside the source
  /// frame are 0 (border_mode: BORDER_ZERO).
  static Float32List _warpToTensor({
    required Uint8List rgba,
    required int frameWidth,
    required int frameHeight,
    required _RotatedRect roi,
    required int outSize,
  }) {
    final out = Float32List(outSize * outSize * 3);
    final widthPx = roi.width * frameWidth;
    final heightPx = roi.height * frameHeight;
    final centerXpx = roi.xCenter * frameWidth;
    final centerYpx = roi.yCenter * frameHeight;
    final cosR = math.cos(roi.rotation);
    final sinR = math.sin(roi.rotation);

    for (var v = 0; v < outSize; v++) {
      final ly = (v + 0.5) / outSize - 0.5;
      for (var u = 0; u < outSize; u++) {
        final lx = (u + 0.5) / outSize - 0.5;
        final rx = cosR * lx - sinR * ly;
        final ry = sinR * lx + cosR * ly;
        final sx = centerXpx + rx * widthPx;
        final sy = centerYpx + ry * heightPx;

        final rgb = _sampleBilinear(rgba, frameWidth, frameHeight, sx, sy);
        final outOffset = (v * outSize + u) * 3;
        out[outOffset] = rgb.$1;
        out[outOffset + 1] = rgb.$2;
        out[outOffset + 2] = rgb.$3;
      }
    }
    return out;
  }

  static (double, double, double) _sampleBilinear(
    Uint8List rgba,
    int width,
    int height,
    double sx,
    double sy,
  ) {
    final x0 = sx.floor();
    final y0 = sy.floor();
    final fx = sx - x0;
    final fy = sy - y0;

    (double, double, double) pixelAt(int x, int y) {
      if (x < 0 || x >= width || y < 0 || y >= height) return (0.0, 0.0, 0.0);
      final offset = (y * width + x) * 4;
      return (
        rgba[offset] / 255.0,
        rgba[offset + 1] / 255.0,
        rgba[offset + 2] / 255.0,
      );
    }

    final p00 = pixelAt(x0, y0);
    final p10 = pixelAt(x0 + 1, y0);
    final p01 = pixelAt(x0, y0 + 1);
    final p11 = pixelAt(x0 + 1, y0 + 1);

    double lerp(double a, double b, double t) => a + (b - a) * t;
    double bilerp(double a, double b, double c, double d) =>
        lerp(lerp(a, b, fx), lerp(c, d, fx), fy);

    return (
      bilerp(p00.$1, p10.$1, p01.$1, p11.$1),
      bilerp(p00.$2, p10.$2, p01.$2, p11.$2),
      bilerp(p00.$3, p10.$3, p01.$3, p11.$3),
    );
  }

  static Uint8List _floatTensorToRgbBytes(Float32List tensor, int size) {
    final out = Uint8List(size * size * 3);
    for (var i = 0; i < out.length; i++) {
      out[i] = (tensor[i] * 255.0).round().clamp(0, 255);
    }
    return out;
  }

  /// Projects a point from `roi`-local [0,1] tensor space into the full
  /// frame's own normalized [0,1] space — LandmarkProjectionCalculator's
  /// exact formula (the has_rect, no-IMAGE_DIMENSIONS branch): center,
  /// rotate, scale, translate. Used for both un-letterboxing palm
  /// detections and projecting hand landmarks back to frame space, since
  /// both are the same "local tensor space -> rotated frame ROI" mapping.
  static double _unprojectX(double localX, double localY, _RotatedRect roi) {
    final x = localX - 0.5, y = localY - 0.5;
    final nx = math.cos(roi.rotation) * x - math.sin(roi.rotation) * y;
    return nx * roi.width + roi.xCenter;
  }

  static double _unprojectY(double localX, double localY, _RotatedRect roi) {
    final x = localX - 0.5, y = localY - 0.5;
    final ny = math.sin(roi.rotation) * x + math.cos(roi.rotation) * y;
    return ny * roi.height + roi.yCenter;
  }

  static Float32List _readFloats(Tensor tensor) {
    final bytes = tensor.data;
    final view = ByteData.sublistView(bytes);
    final count = bytes.length ~/ 4;
    final out = Float32List(count);
    for (var i = 0; i < count; i++) {
      out[i] = view.getFloat32(i * 4, Endian.little);
    }
    return out;
  }
}

class _Anchor {
  final double x, y, w, h;
  const _Anchor(this.x, this.y, this.w, this.h);
}

class _Point {
  final double x, y;
  const _Point(this.x, this.y);
}

class _Point3 {
  final double x, y, z;
  const _Point3(this.x, this.y, this.z);
}

class _Detection {
  final double score;
  final double xmin, ymin, xmax, ymax;
  final List<_Point> keypoints;
  const _Detection({
    required this.score,
    required this.xmin,
    required this.ymin,
    required this.xmax,
    required this.ymax,
    required this.keypoints,
  });
}

/// A rotated rectangle, normalized to a reference frame — MediaPipe's
/// NormalizedRect (x_center, y_center, width, height, rotation in radians).
class _RotatedRect {
  final double xCenter, yCenter, width, height, rotation;
  const _RotatedRect({
    required this.xCenter,
    required this.yCenter,
    required this.width,
    required this.height,
    required this.rotation,
  });
}

double _normalizeRadians(double angle) {
  return angle - 2 * math.pi * ((angle + math.pi) / (2 * math.pi)).floor();
}
