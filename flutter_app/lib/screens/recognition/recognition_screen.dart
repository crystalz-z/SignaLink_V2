import 'dart:async';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:camera_windows/camera_windows.dart';
import 'package:flutter/foundation.dart' show compute, debugPrint, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_landmarker/hand_landmarker.dart' show Landmark;
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_status_colors.dart';
import '../../models/settings_models.dart';
import '../../providers/captured_frames_provider.dart';
import '../../providers/current_word_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/letter_capture_log_provider.dart';
import '../../providers/recognition_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/camera_permission.dart';
import '../../services/frame_inference_isolate.dart' show encodePreviewJpeg;
import '../../services/recognition_router.dart';
import '../../services/recognition_service.dart' show FrameRecognition;
import '../camera_error/camera_error_screen.dart';
import '../../widgets/captured_frame_strip.dart';
import '../../widgets/confidence_bar.dart';
import '../../widgets/corner_guides.dart';

/// The only predicted class that never qualifies for the capture gate — no
/// hand detected at all, so there's nothing to hold/lock in. "del" and
/// "space" DO qualify (see [_handleLockedInLetter]): they're real gestures
/// that edit the Current Word, just not ones added to the captured-frame
/// thumbnail gallery.
const _excludedFromCapture = {'nothing'};

class RecognitionScreen extends ConsumerStatefulWidget {
  const RecognitionScreen({super.key});

  @override
  ConsumerState<RecognitionScreen> createState() => _RecognitionScreenState();
}

class _RecognitionScreenState extends ConsumerState<RecognitionScreen> {
  final RecognitionRouter _recognitionService = RecognitionRouter();

  // 300-400ms is the target range on the current reference hardware (Redmi
  // Note 14 5G / Dimensity 7025 Ultra) — fast enough that the GPU-delegate
  // landmark pipeline comfortably keeps up, snappier than the 600ms this
  // was previously raised to for budget hardware (e.g. Exynos 850-class
  // devices). Do not drop below 250ms: thermal/battery drain from
  // sustained inference starts outweighing the responsiveness gain well
  // before that point.
  static const _inferenceThrottle = Duration(milliseconds: 350);
  static const _captureSustainDuration = Duration(milliseconds: 1500);
  // How long a single off-class/low-confidence frame is tolerated before
  // the streak actually resets — one noisy inference cycle (~250ms) was
  // enough to zero out an otherwise-solid 1.5s hold.
  static const _flickerGrace = Duration(milliseconds: 400);

  CameraController? _controller;
  bool _busy = false;
  bool _initializing = true;
  DateTime? _lastInferenceAt;
  bool _cameraInitializationRetryUsed = false;

  /// Every camera the device reported, cached from [_init] — used by
  /// [_flipCamera] to find the opposite-facing camera without re-querying,
  /// and to decide whether the flip button should even show (hidden when
  /// there's only one lens direction available).
  List<CameraDescription> _cameras = [];

  /// Raw hand landmark points from the most recent frame — see
  /// [RecognitionRouter.lastLandmarks]. Debug/visual-alignment overlay only
  /// (see [_LandmarkPainter]); always null on iOS/Windows or when no hand
  /// is currently detected. Updated in [_runInference], which runs on the
  /// same ~4x/second throttled cadence as inference itself.
  List<Landmark>? _lastLandmarks;

  // Sustained-confidence capture gate: a letter is only logged to history
  // once it's been the top prediction above threshold continuously for
  // 1.5s. A drop/change lasting less than _flickerGrace is tolerated as
  // inference noise rather than resetting the whole hold; _sustainedCaptured
  // makes sure a single sustained hold only fires once instead of
  // re-capturing every frame for the rest of the hold.
  String? _sustainedLetter;
  DateTime? _sustainedSince;
  bool _sustainedCaptured = false;
  DateTime? _flickerSince;

  // CameraController only surfaces the *first* camera error it ever sees
  // (see its onCameraError usage internally) and doesn't reflect later ones
  // in the UI. Subscribing directly catches a source disconnecting mid-session
  // (e.g. a virtual camera app like Iriun closing) instead of the screen
  // silently freezing on the last frame with no visible error.
  StreamSubscription<CameraErrorEvent>? _errorSub;

  // The official camera_windows plugin has no live frame-streaming support,
  // so Windows uses a community fork's separate FrameAvailabledEvent stream
  // (raw RGBA bytes) instead of CameraController.startImageStream. See
  // pubspec.yaml for why this fork is pinned to a specific commit.
  StreamSubscription<FrameAvailabledEvent>? _windowsFrameSub;

  // Serializes camera teardown against the next instance's init across
  // screen navigations. State.dispose() can't be async (Flutter's widget
  // lifecycle forbids awaiting inside it), so it used to fire the
  // controller's disposal with `unawaited()` and return immediately.
  // Navigating Home -> Recognition -> Home -> Recognition quickly enough
  // meant the new instance's CameraController.initialize() could run
  // before the previous instance's controller.dispose() had actually
  // released the native camera handle. On Windows that race surfaces as
  // "Camera unavailable: The remote procedure call failed." rather than a
  // clearer busy/in-use error, since Media Foundation doesn't like two
  // sessions touching the same capture device at once. This is `static`
  // (shared across instances, not per-instance state) specifically so the
  // *next* instance's [_init] can await the *previous* instance's
  // in-flight teardown before touching the camera at all.
  static Future<void>? _pendingCameraDispose;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      // Wait for any previous instance's camera teardown to actually
      // finish before creating a new CameraController — see
      // _pendingCameraDispose's doc comment for why this matters on
      // Windows specifically. A failed prior disposal shouldn't block this
      // instance's own init, so its error (if any) is swallowed here.
      try {
        await _pendingCameraDispose;
      } catch (_) {}

      await _recognitionService.load();

      // Checked *before* touching the camera at all: CameraController's own
      // initialize() has its own internal Android permission-request logic
      // that fires whenever permission isn't yet granted, independent of
      // this check. Without this, _initializeFirstWorkingCamera()'s
      // candidate loop below could trigger that native prompt once per
      // camera candidate tried. See camera_permission.dart.
      if (!await ensureCameraPermission()) {
        throw CameraException(
          'cameraPermissionDenied',
          'Camera permission was not granted.',
        );
      }

      final cameras = await availableCameras();
      if (kDebugMode) {
        debugPrint('Detected ${cameras.length} camera(s):');
        for (final c in cameras) {
          debugPrint(
            '  - ${c.name} | lens: ${c.lensDirection} | '
            'sensorOrientation: ${c.sensorOrientation}',
          );
        }
      }
      if (cameras.isEmpty) {
        throw CameraException('noCameraFound', 'No camera was detected.');
      }
      _cameras = cameras;

      // Prefer a back camera if one is reported, but don't assume one
      // exists or that it's actually usable: some sources (a desktop with
      // no "back" concept, a virtual camera like Iriun/Camo that doesn't
      // report lensDirection.back, or — on Windows — a camera whose native
      // format has no available decoder) mean the "preferred" candidate can
      // be absent or non-functional. Try candidates in preference order
      // until one actually initializes rather than hard-failing on the
      // first pick.
      // Back camera is the deliberate default, not just a fallback: ASL
      // training data (and MediaPipe hand-landmark conventions generally)
      // assume a natural, non-mirrored view of the hand — the third-person
      // view a back camera gives, not the mirror-flipped view a front
      // ("selfie") camera typically produces. A front-first ordering was
      // tried temporarily for tablet testing; using it as the live default
      // is a strong suspect for systematic (not random) misclassification,
      // since it would feed the model a mirror-flipped hand relative to
      // what it was trained on.
      _cameraInitializationRetryUsed = false;

      final ordered = [
        ...cameras.where((c) => c.lensDirection == CameraLensDirection.back),
        ...cameras.where((c) => c.lensDirection != CameraLensDirection.back),
      ];
      final controller = await _initializeFirstWorkingCamera(ordered);
      if (!mounted) {
        await controller.dispose();
        return;
      }

      _controller = controller;
      _errorSub = CameraPlatform.instance
          .onCameraError(controller.cameraId)
          .listen(
            (event) => ref
                .read(recognitionProvider.notifier)
                .setError('Camera unavailable: ${event.description}'),
          );
      if (!ref.read(recognitionProvider).isPaused) {
        await _startStreaming(controller);
      }
      setState(() => _initializing = false);
    } catch (e) {
      if (!mounted) return;
      if (_isCameraInitializationError(e)) {
        await _showCameraErrorDialog();
      } else {
        ref.read(recognitionProvider.notifier).setError(_friendlyError(e));
      }
      if (mounted) setState(() => _initializing = false);
    }
  }

  Future<CameraController> _initializeFirstWorkingCamera(
    List<CameraDescription> cameras,
  ) async {
    for (var i = 0; i < cameras.length; i++) {
      try {
        return await _initializeCamera(cameras[i]);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Camera "${cameras[i].name}" failed to initialize: $e');
        }
        if (i == cameras.length - 1) rethrow;
      }
    }
    throw CameraException('noCameraFound', 'No camera was detected.');
  }

  bool _isCameraInitializationError(Object error) {
    final text = error.toString().toLowerCase();
    return error is CameraException ||
        text.contains('camera') ||
        text.contains('remote procedure call') ||
        text.contains('rpc');
  }

  bool _isRpcCameraFailure(Object error) {
    final text = error.toString().toLowerCase();
    if (error is CameraException) {
      final description = (error.description ?? '').toLowerCase();
      return description.contains('remote procedure call') ||
          description.contains('rpc');
    }
    return text.contains('remote procedure call') ||
        text.contains('rpc') ||
        text.contains('media foundation');
  }

  Future<void> _showCameraErrorDialog() async {
    if (!mounted) return;
    await CameraErrorDialog.show(
      context,
      onRetry: () async {
        if (!mounted) return;
        Navigator.of(context).pop();
        if (mounted) {
          setState(() => _initializing = true);
          await _init();
        }
      },
    );
  }

  /// Always requests the highest resolution preset regardless of the
  /// Settings screen's Camera Quality choice — low/medium presets were
  /// producing visibly pixelated preview frames on the reference hardware.
  /// [quality] is intentionally unused; kept as a parameter so the
  /// `ref.listen(settingsProvider.select((s) => s.cameraQuality), ...)`
  /// live-reinit hook in [build] still compiles/works unchanged even though
  /// it no longer affects the actual resolution.
  ResolutionPreset _resolutionFor(CameraQuality quality) =>
      ResolutionPreset.high;

  Future<CameraController> _initializeCamera(CameraDescription camera) async {
    _recognitionService.sensorOrientation = camera.sensorOrientation;
    final quality = ref.read(settingsProvider).cameraQuality;
    final controller = CameraController(
      camera,
      _resolutionFor(quality),
      enableAudio: false,
    );
    try {
      await controller.initialize();
      if (kDebugMode) {
        debugPrint(
          '[CAMERA-INIT] platform=${Platform.operatingSystem} '
          'previewSize=${controller.value.previewSize} '
          'aspectRatio=${controller.value.aspectRatio}',
        );
      }
      return controller;
    } catch (e) {
      await controller.dispose();
      if (_isRpcCameraFailure(e) && !_cameraInitializationRetryUsed) {
        _cameraInitializationRetryUsed = true;
        await Future<void>.delayed(const Duration(milliseconds: 500));
        return _initializeCamera(camera);
      }
      rethrow;
    }
  }

  /// Disposes the current controller and creates a fresh one at
  /// [newDescription], preserving stream/pause state. `CameraController`
  /// has no "swap description/resolution in place" API, so this dispose
  /// -then-reinitialize dance is shared by both callers that need to
  /// rebuild the controller mid-session: the Camera Quality live-reinit
  /// ([_reinitializeCameraForQualityChange]) and the front/back flip button
  /// ([_flipCamera]).
  Future<void> _swapController(CameraDescription newDescription) async {
    final oldController = _controller;
    if (oldController == null || !oldController.value.isInitialized) return;

    final wasStreaming = !ref.read(recognitionProvider).isPaused;

    await _stopStreaming(oldController);
    await oldController.dispose();
    if (!mounted) return;
    setState(() => _controller = null);

    _cameraInitializationRetryUsed = false;
    try {
      final newController = await _initializeCamera(newDescription);
      if (!mounted) {
        await newController.dispose();
        return;
      }
      setState(() => _controller = newController);
      if (wasStreaming) {
        await _startStreaming(newController);
      }
    } catch (e) {
      if (!mounted) return;
      ref.read(recognitionProvider.notifier).setError(_friendlyError(e));
    }
  }

  /// See the `ref.listen` call in [build] — rebuilds the controller at the
  /// same [CameraDescription] whenever the Camera Quality setting changes.
  Future<void> _reinitializeCameraForQualityChange() async {
    final description = _controller?.description;
    if (description == null) return;
    await _swapController(description);
  }

  /// Switches to the opposite-facing camera (front↔back). No-op if only one
  /// lens direction is available — see [_hasMultipleCameras], which also
  /// gates whether the flip button is even shown.
  Future<void> _flipCamera() async {
    final current = _controller?.description;
    if (current == null) return;
    final next = _cameras.firstWhere(
      (c) => c.lensDirection != current.lensDirection,
      orElse: () => current,
    );
    if (next == current) return;
    await _swapController(next);
  }

  bool get _hasMultipleCameras =>
      _cameras.map((c) => c.lensDirection).toSet().length > 1;

  String _friendlyError(Object e) {
    if (e is CameraException) {
      return 'Camera unavailable: ${e.description ?? e.code}';
    }
    return 'Recognition unavailable: $e';
  }

  /// Replaces the old manual "Confirm" button: captures now happen
  /// automatically via the sustained-confidence gate, so this just reflects
  /// that state — spinning while below threshold/still accumulating hold
  /// time, a checkmark once the current prediction has genuinely locked in.
  /// [compact] drops the text label (keeping just the icon/spinner) on
  /// narrow screens — see [build]'s `isCompact` — where the full "Locked" /
  /// "Recognizing…" label was crowding the predicted-letter card's icon +
  /// text + indicator Row past the point of fitting comfortably.
  Widget _buildLockIndicator(
    BuildContext context, {
    required bool locked,
    bool compact = false,
  }) {
    final statusColors = context.statusColors;
    if (locked) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: statusColors.success,
            size: 20,
          ),
          if (!compact) ...[
            const SizedBox(width: 6),
            Text(
              'Locked',
              style: TextStyle(
                color: statusColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        if (!compact) ...[
          const SizedBox(width: 8),
          Text('Recognizing…', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ],
    );
  }

  /// The spelled-sentence card: shows the letters captured so far as live
  /// text (not just the thumbnail strip). Save/Clear now live in
  /// [_buildSentenceActionButtons] instead, pinned outside the scrollable
  /// content area — see [build]'s doc comment on why they were split apart
  /// (buttons must never scroll off-screen; the text itself is capped and
  /// scrolls internally if a sentence gets long). Reads
  /// [currentWordProvider] (name unchanged — this is a UI copy rename, not
  /// a data-model rename), which [_handleLockedInLetter] updates as
  /// letters/del/space lock in.
  Widget _buildCurrentSentenceCard(
    BuildContext context,
    ThemeData theme,
    double cardPadding, {
    required double maxHeight,
  }) {
    final currentWord = ref.watch(currentWordProvider);
    final hasContent = !currentWord.isEmpty;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CURRENT SENTENCE',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            // A long sentence scrolls internally within the card's capped
            // height rather than growing the card (and pushing Save/Clear
            // around) or clipping the tail silently.
            Flexible(
              child: SingleChildScrollView(
                child: Text(
                  hasContent
                      ? currentWord.text
                      : 'Start signing to spell a sentence…',
                  style: hasContent
                      ? theme.textTheme.headlineMedium
                      : theme.textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Save/Clear — split out from [_buildCurrentSentenceCard] so they can be
  /// pinned outside the scrollable content column (see [build]) instead of
  /// living inside a card whose height is capped/scrollable; a button
  /// anchored inside scrolling content risks being scrolled out of view,
  /// which is exactly what "Ensure Save/Clear buttons are never pushed
  /// off-screen" rules out.
  Widget _buildSentenceActionButtons(BuildContext context) {
    final currentWord = ref.watch(currentWordProvider);
    final hasContent = !currentWord.isEmpty;

    void saveWord() {
      ref
          .read(historyProvider.notifier)
          .add(currentWord.text, currentWord.averageConfidence ?? 0.0);
      ref.read(currentWordProvider.notifier).clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sentence saved to History')),
      );
    }

    void clearWord() => ref.read(currentWordProvider.notifier).clear();

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: hasContent ? clearWord : null,
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: const Text('Clear'),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: hasContent ? saveWord : null,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: const Text('Save'),
            ),
          ),
        ),
      ],
    );
  }

  /// The predicted-letter card's icon-box content. For "del"/"space" — not
  /// real letters, so a big glyph reads as a mistake — shows the matching
  /// reference image from assets/images/signs/ if one exists (same asset
  /// set Learn Signs uses), falling back to an icon if it doesn't (same
  /// errorBuilder pattern Learn Signs' _SignCard already uses). Anything
  /// else is a real letter, shown as before.
  Widget _buildPredictedIcon(
    String letter,
    Color color,
    TextStyle? letterStyle,
  ) {
    switch (letter) {
      case 'del':
        return Image.asset(
          'assets/images/signs/del.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              Icon(Icons.backspace_rounded, color: color, size: 28),
        );
      case 'space':
        return Image.asset(
          'assets/images/signs/space.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) =>
              Icon(Icons.space_bar_rounded, color: color, size: 28),
        );
      default:
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(letter, maxLines: 1, style: letterStyle),
        );
    }
  }

  Widget _buildLiveBadge(BuildContext context, bool isPaused) {
    final statusColors = context.statusColors;
    final color = isPaused ? statusColors.warning : statusColors.success;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 6),
        Text(
          isPaused ? 'Paused' : 'Live',
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  /// Camera frames arrive at ~30fps, but inference doesn't need to (and
  /// shouldn't, to keep the camera preview smooth) run on every single one:
  /// skip frames that land inside the throttle window before even reaching
  /// the background isolate.
  bool _shouldRunInference() {
    if (_busy || ref.read(recognitionProvider).isPaused) return false;
    final now = DateTime.now();
    if (_lastInferenceAt != null &&
        now.difference(_lastInferenceAt!) < _inferenceThrottle) {
      return false;
    }
    _lastInferenceAt = now;
    _busy = true;
    return true;
  }

  void _onFrame(CameraImage image) {
    if (!_shouldRunInference()) return;
    _runInference(_recognitionService.processFrame(image));
  }

  /// Windows equivalent of [_onFrame]: the fork's frame event carries a raw
  /// RGBA byte buffer (no CameraImage/plane structure), sized to the
  /// controller's negotiated preview resolution.
  void _onWindowsFrame(FrameAvailabledEvent event) {
    final previewSize = _controller?.value.previewSize;
    if (previewSize == null || !_shouldRunInference()) return;
    _runInference(
      _recognitionService.processRgba(
        event.bytes,
        previewSize.width.toInt(),
        previewSize.height.toInt(),
      ),
    );
  }

  /// Preprocessing (pixel conversion, crop, resize) and interpreter.invoke()
  /// all happen inside [future], off the UI isolate — see
  /// frame_inference_isolate.dart — so awaiting it here never blocks the
  /// camera preview from rendering.
  Future<void> _runInference(Future<FrameRecognition?> future) async {
    try {
      final frame = await future;
      if (!mounted) return;
      setState(() => _lastLandmarks = _recognitionService.lastLandmarks);
      await _handleFrameResult(frame);
    } catch (e) {
      if (!mounted) return;
      ref.read(recognitionProvider.notifier).setError(_friendlyError(e));
    } finally {
      _busy = false;
    }
  }

  Future<void> _handleFrameResult(FrameRecognition? frame) async {
    if (frame == null) return;
    ref
        .read(recognitionProvider.notifier)
        .setResult(frame.result.letter, frame.result.confidence);
    await _updateCaptureGate(frame);
  }

  /// Only locks in a capture once the *same* prediction has been the top
  /// prediction above threshold continuously for 1.5s. Any confidence drop
  /// below threshold or change of predicted class resets the rolling timer,
  /// and a captured streak only fires once (via [_sustainedCaptured])
  /// instead of re-capturing every remaining frame of the same hold. Only
  /// "nothing" (no hand detected) never qualifies — see
  /// [_excludedFromCapture].
  Future<void> _updateCaptureGate(FrameRecognition frame) async {
    final letter = frame.result.letter;
    final confidence = frame.result.confidence;
    final threshold = ref
        .read(settingsProvider)
        .sensitivity
        .confidenceThreshold;
    final qualifies =
        confidence >= threshold && !_excludedFromCapture.contains(letter);
    final now = DateTime.now();
    final onTrack = qualifies && letter == _sustainedLetter;

    if (onTrack) {
      _flickerSince = null; // back on track; forgive any earlier blip
    } else if (_sustainedLetter != null &&
        now.difference(_flickerSince ??= now) < _flickerGrace) {
      return; // single noisy frame mid-streak — tolerate, keep hold alive
    } else {
      _sustainedLetter = qualifies ? letter : null;
      _sustainedSince = qualifies ? now : null;
      _sustainedCaptured = false;
      _flickerSince = null;
      return;
    }

    if (_sustainedCaptured) return;
    final sustainedSince = _sustainedSince;
    if (sustainedSince != null &&
        now.difference(sustainedSince) >= _captureSustainDuration) {
      _sustainedCaptured = true;
      await _handleLockedInLetter(letter, confidence, frame.previewRgbBytes);
    }
  }

  /// Dispatches a locked-in capture-gate prediction. Every lock-in — a
  /// letter, "del", or "space" — is logged to the durable per-capture
  /// history ([letterCaptureLogProvider]) regardless of what it does next:
  /// - "del" removes the last character of the Current Word.
  /// - "space" appends a space to the Current Word.
  /// - Anything else is a real letter: appended to the Current Word, and
  ///   (only for real letters) added to the captured-frame thumbnail
  ///   gallery. The JPEG thumbnail is only encoded here, on the rare frame
  ///   that actually satisfies the gate — not on every inference cycle.
  ///   Encoding used to happen unconditionally inside the inference isolate
  ///   for every throttled frame (~4x/second) regardless of whether it was
  ///   ever kept, which was pure wasted work (and, on lower-end devices, a
  ///   real contributor to camera preview jank since it competed for the
  ///   same isolate's CPU time as the next frame's preprocessing/invoke).
  Future<void> _handleLockedInLetter(
    String letter,
    double confidence,
    Uint8List previewRgbBytes,
  ) async {
    if (ref.read(settingsProvider).hapticFeedback) {
      // Called directly on the main/UI isolate — _handleLockedInLetter is
      // invoked synchronously from the frame-result callback chain, never
      // from a background Isolate, so this reaches the platform channel
      // without any isolate hop.
      HapticFeedback.mediumImpact();
    }
    ref.read(letterCaptureLogProvider.notifier).log(letter, confidence);

    if (letter == 'del') {
      ref.read(currentWordProvider.notifier).deleteLast();
      return;
    }
    if (letter == 'space') {
      ref.read(currentWordProvider.notifier).appendSpace();
      return;
    }

    ref.read(currentWordProvider.notifier).appendLetter(letter, confidence);
    final rgbBytes = await _recognitionService.buildCapturePreviewRgb(
      previewRgbBytes,
    );
    final jpeg = await compute(encodePreviewJpeg, rgbBytes);
    if (!mounted) return;
    ref
        .read(capturedFramesProvider.notifier)
        .add(letter: letter, confidence: confidence, imageBytes: jpeg);
  }

  Future<void> _togglePause() async {
    final controller = _controller;
    final notifier = ref.read(recognitionProvider.notifier);
    final willPause = !ref.read(recognitionProvider).isPaused;
    notifier.togglePause();
    if (controller == null || !controller.value.isInitialized) return;
    if (willPause) {
      await _stopStreaming(controller);
    } else {
      await _startStreaming(controller);
    }
  }

  Future<void> _startStreaming(CameraController controller) async {
    if (Platform.isWindows) {
      if (_windowsFrameSub != null) return;
      _windowsFrameSub = (CameraPlatform.instance as CameraWindows)
          .onFrameAvailable(controller.cameraId)
          .listen(_onWindowsFrame);
    } else if (!controller.value.isStreamingImages) {
      await controller.startImageStream(_onFrame);
    }
  }

  Future<void> _stopStreaming(CameraController controller) async {
    if (Platform.isWindows) {
      await _windowsFrameSub?.cancel();
      _windowsFrameSub = null;
    } else if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    _windowsFrameSub?.cancel();
    _errorSub?.cancel();
    if (controller != null) {
      _controller = null;
      // Tracked (not just fire-and-forgotten via unawaited) so the next
      // instance's _init() can await this actually finishing — see
      // _pendingCameraDispose's doc comment.
      _pendingCameraDispose = _disposeController(controller);
    }
    _recognitionService.dispose();
    super.dispose();
  }

  Future<void> _disposeController(CameraController controller) async {
    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
    await controller.dispose();
  }

  /// The predicted-letter card, or the idle/error placeholder in its place
  /// — wrapped in its own [Consumer] so watching [recognitionProvider]
  /// (whose `result` field updates on every throttled inference tick, ~3x/
  /// second) only rebuilds this card, not the camera preview Stack, corner
  /// guides, or anything else in [build]. Previously `result`/`isPaused`
  /// were read via a single `ref.watch(recognitionProvider)` at the top of
  /// `build`, so every prediction tick rebuilt the *entire* screen —
  /// wasted work the camera texture and corner-guide painter don't need to
  /// repeat on a timer they have nothing to do with.
  Widget _buildPredictionCard(
    ThemeData theme,
    ColorScheme colorScheme,
    double cardPadding,
    double letterBoxSize,
    bool isCompact,
  ) {
    return Consumer(
      builder: (context, ref, _) {
        final state = ref.watch(recognitionProvider);
        final result = state.result;
        // "nothing" (no hand detected) hides the predicted-letter card
        // entirely rather than showing it with a "nothing" glyph — the
        // idle placeholder below covers that state instead. A genuine
        // null result (before the very first inference, or an error)
        // still shows that placeholder with its own status message.
        final showPredictedCard = result != null && result.letter != 'nothing';

        if (!showPredictedCard) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(
              color: theme.cardTheme.color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              state.error ??
                  (_initializing
                      ? 'Starting camera and loading model…'
                      : 'Hold a sign steady in the frame to recognize it.'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          );
        }

        // No ConstrainedBox/maxHeight here on purpose: this used to be
        // capped at a fixed 116px, but the icon row (up to 56px tall) +
        // 10px gap + the confidence bar (label row + gap + track, ~36px) +
        // top/bottom card padding (up to 40px) adds up to ~140-150px on
        // every single render where a letter is actually predicted — the
        // cap wasn't a rare-case safety net, it was undersized for the
        // card's normal content and threw a bottom overflow (visually
        // pinned to the ConfidenceBar row, its last/lowest child) every
        // time a prediction appeared. This card's content is inherently
        // bounded (one letter/icon, two short fixed labels, one bar) with
        // no user-supplied text that can grow unboundedly — unlike the
        // current-sentence card below, it doesn't need an artificial cap;
        // mainAxisSize.min sizes it to its real content, and the
        // SingleChildScrollView wrapping the whole content column (see
        // build()) is still there as the actual safety net if a device's
        // text-scale setting ever pushes it taller than expected.
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: letterBoxSize,
                    height: letterBoxSize,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _buildPredictedIcon(
                      result.letter,
                      colorScheme.primary,
                      theme.textTheme.headlineLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: isCompact ? 10 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Predicted Letter',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          result.letter,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                  _buildLockIndicator(
                    context,
                    locked:
                        _sustainedCaptured &&
                        _sustainedLetter == result.letter,
                    compact: isCompact,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ConfidenceBar(confidence: result.confidence),
            ],
          ),
        );
      },
    );
  }

  /// Captured-signs gallery, wrapped in its own [Consumer] for the same
  /// reason as [_buildPredictionCard]: [capturedFramesProvider] only
  /// changes on an actual capture-gate lock-in (infrequent), but reading
  /// it via a top-level `ref.watch` still coupled the whole screen's
  /// rebuild to it. Returns [SizedBox.shrink] when empty so the caller
  /// doesn't need its own visibility check.
  Widget _buildCapturedGallery(ThemeData theme) {
    return Consumer(
      builder: (context, ref, _) {
        final capturedFrames = ref.watch(capturedFramesProvider);
        if (capturedFrames.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Text(
              'CAPTURED SIGNS',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.textTheme.labelMedium?.color?.withValues(
                  alpha: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 10),
            CapturedFrameStrip(frames: capturedFrames),
          ],
        );
      },
    );
  }

  /// The camera preview area: fills its entire container edge-to-edge at
  /// the camera's native aspect ratio via a manual cover-fit (ClipRect +
  /// OverflowBox + FittedBox(fit: cover) around a tightly-sized SizedBox)
  /// rather than [AspectRatio]'s letterbox/pillarbox behavior — that
  /// previously left visible gaps above/below (or left/right) the preview
  /// whenever the container's aspect ratio didn't exactly match the
  /// camera's. `CameraPreview` sizes its texture via its own internal
  /// `AspectRatio`, which only has room to act when given *loose*
  /// constraints — a `SizedBox` gives *tight* ones, so whatever width/
  /// height this box declares is what the texture gets stretched to fill,
  /// correct aspect ratio or not. That's why getting the box dimensions
  /// right per-platform matters, not just cosmetic:
  ///  - Android/iOS: `previewSize` is reported in the sensor's landscape
  ///    orientation regardless of how the app is displaying it, so width/
  ///    height must be swapped or the box ends up the wrong way round.
  ///  - Windows: `camera_windows_patched` reports `previewSize` as the
  ///    literal negotiated Media Foundation frame width/height (e.g.
  ///    1280x720) — a webcam has no sensor-orientation-vs-display concept
  ///    the way a phone camera does, so there is nothing to unswap.
  ///    Applying the Android swap here anyway fed a landscape-shaped
  ///    texture into a portrait-shaped tight box, which is what was
  ///    actually causing the severe horizontal stretch on Windows (not a
  ///    bad `aspectRatio` value or a FittedBox/cover bug — cover-fit only
  ///    ever scales uniformly and crops; it can't distort on its own).
  /// Corner guides and the landmark overlay are siblings *inside* this
  /// same box (before the cover scaling) so they're painted in the same
  /// coordinate space `CameraPreview` itself renders in, and a
  /// `Positioned.fill` around the whole thing (see [build]) lines guides
  /// up exactly with the visible edges since cover-fit — unlike
  /// letterboxing — never leaves a gap between the container and the
  /// rendered preview.
  Widget _buildCameraFill({
    required CameraController controller,
    required bool mirror,
    required ColorScheme colorScheme,
    required bool showLandmarkOverlay,
  }) {
    final previewSize = controller.value.previewSize;
    if (previewSize == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final boxWidth = Platform.isWindows ? previewSize.width : previewSize.height;
    final boxHeight = Platform.isWindows ? previewSize.height : previewSize.width;
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: boxWidth,
            height: boxHeight,
            child: Transform(
              alignment: Alignment.center,
              transform: mirror
                  ? Matrix4.diagonal3Values(-1.0, 1.0, 1.0)
                  : Matrix4.identity(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Isolated in its own repaint boundary so the landmark
                  // overlay's CustomPaint (which repaints on every
                  // throttled inference cycle as points move) doesn't
                  // force the camera texture layer to also repaint, and
                  // vice versa.
                  RepaintBoundary(child: CameraPreview(controller)),
                  if (showLandmarkOverlay && _lastLandmarks != null)
                    CustomPaint(
                      painter: _LandmarkPainter(
                        _lastLandmarks!,
                        colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Live-applies a Camera Quality change made in Settings while this
    // screen is already active, instead of only taking effect on the next
    // full re-init (e.g. leaving and reopening this tab). ref.listen only
    // fires on genuine changes after this subscription is registered, so
    // this never fires from the initial build.
    ref.listen(settingsProvider.select((s) => s.cameraQuality), (
      previous,
      next,
    ) {
      _reinitializeCameraForQualityChange();
    });

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // .select() rather than a full ref.watch(recognitionProvider): isPaused
    // is the only field this level of the tree needs (for the paused
    // overlay, the Live/Paused badge, and the Pause/Resume button label),
    // so a change to `result` (every inference tick) or `error` doesn't
    // rebuild any of this — see _buildPredictionCard for where `result`
    // actually gets watched.
    final isPaused = ref.watch(recognitionProvider.select((s) => s.isPaused));
    final controller = _controller;
    final cameraReady = controller != null && controller.value.isInitialized;
    final settings = ref.watch(settingsProvider);

    // Sizes below were tuned against a ~412dp-wide reference device. Below
    // ~400dp logical width (e.g. a 720px-wide HD+ phone, roughly
    // 360-400dp) several fixed sizes stop fitting comfortably — the
    // predicted-letter icon box crowds its Row, card padding eats a
    // disproportionate share of the width, and the lock indicator's text
    // label has nowhere left to go. `isCompact` scales those specific
    // spots down instead of a full responsive-typography system, since the
    // rest of the layout (FittedBox letter displays, wrapping Text, the
    // scrollable content area) already degrades gracefully on its own.
    final isCompact = MediaQuery.sizeOf(context).width < 400;
    final screenPadding = isCompact ? 14.0 : 20.0;
    final cardPadding = isCompact ? 16.0 : 20.0;
    final letterBoxSize = isCompact ? 44.0 : 56.0;
    // Available height varies a lot more across "small phone" vs "tall
    // phone" vs "Windows window" than width does, so these are sized off
    // the actual viewport height rather than a fixed constant — capped
    // low enough that even a short window (a resized Windows app, or a
    // phone in a multi-window split) can fit predicted-letter card +
    // gallery + sentence card + buttons without the SingleChildScrollView
    // safety net below ever actually needing to engage.
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final sentenceCardMaxHeight = (viewportHeight * 0.13).clamp(72.0, 120.0);

    return Scaffold(
      // Bottom nav is deliberately hidden on this screen entirely — the
      // back arrow below is the only way out, keeping the layout focused
      // on the capped-height camera preview and the cards beneath it.
      bottomNavigationBar: null,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed(AppRoutes.home),
        ),
        title: const Text('ASL Recognition'),
        actions: [
          // Moved here from an overlay atop the camera preview: any
          // position over the preview risks colliding with the corner
          // guides at some screen size, and the header is the one place
          // guaranteed never to overlap them. Front/back is an Android
          // lens concept — on Windows a webcam has no such distinction,
          // so this never shows there even if the OS happens to report
          // more than one capture device.
          if (!Platform.isWindows && _hasMultipleCameras)
            IconButton(
              icon: const Icon(Icons.flip_camera_ios_rounded),
              tooltip: 'Switch camera',
              onPressed: _flipCamera,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _buildLiveBadge(context, isPaused)),
          ),
        ],
      ),
      body: Column(
        children: [
          // ~48% of the body height (was 50/50, then 45/55, then trimmed to
          // 40/60 after real-device/Windows testing showed the content
          // column below still overflowing; raised back to 48/52 once that
          // overflow was fixed at its actual root cause — see
          // _buildPredictionCard's doc comment — rather than by leaving the
          // camera undersized) via a manual cover-fit rather than
          // AspectRatio's letterbox/pillarbox, so the preview fills this
          // whole area edge-to-edge with no gaps.
          Expanded(
            flex: 12,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    color: AppColors.cameraBackdrop,
                    child: cameraReady
                        ? _buildCameraFill(
                            controller: controller,
                            mirror:
                                controller.description.lensDirection ==
                                    CameraLensDirection.front &&
                                !settings.mirrorCamera,
                            colorScheme: colorScheme,
                            showLandmarkOverlay: settings.showLandmarkOverlay,
                          )
                        : Center(
                            child: _initializing
                                ? const CircularProgressIndicator()
                                : Icon(
                                    Icons.videocam_off_rounded,
                                    color: Colors.white.withValues(alpha: 0.25),
                                    size: 64,
                                  ),
                          ),
                  ),
                ),
                // Sized to the exact same box as the preview fill above —
                // cover-fit means that box always exactly matches the
                // visible preview edges (no letterbox gap to overshoot),
                // so this now lines up correctly without needing to be
                // nested inside the preview's own widget tree.
                if (cameraReady)
                  Positioned.fill(
                    child: CornerGuides(
                      color: colorScheme.primary.withValues(alpha: 0.9),
                    ),
                  ),
                if (isPaused)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.55),
                      child: const Center(
                        child: Text(
                          'PAUSED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 13,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.all(screenPadding),
                child: Column(
                  children: [
                    // A SingleChildScrollView safety net, not the primary
                    // fit mechanism: the predicted-letter card and
                    // gallery are height-capped and the sentence card is
                    // capped to a fraction of the viewport (see
                    // sentenceCardMaxHeight above), so in the normal case
                    // nothing here actually needs to scroll. It's there
                    // so a genuinely tiny viewport (a small phone in
                    // landscape, or a hand-shrunk Windows window) degrades
                    // to a scroll instead of an overflow banner, per "fix
                    // sizing directly so everything fits without scroll —
                    // wrap in SingleChildScrollView only if content
                    // genuinely can't fit even after trimming."
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPredictionCard(
                              theme,
                              colorScheme,
                              cardPadding,
                              letterBoxSize,
                              isCompact,
                            ),
                            _buildCapturedGallery(theme),
                            const SizedBox(height: 10),
                            _buildCurrentSentenceCard(
                              context,
                              theme,
                              cardPadding,
                              maxHeight: sentenceCardMaxHeight,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Pinned outside the scrollable area above — see
                    // _buildCurrentSentenceCard's doc comment — so these
                    // can never be scrolled out of view.
                    _buildSentenceActionButtons(context),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _togglePause,
                        icon: Icon(
                          isPaused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                        ),
                        label: Text(isPaused ? 'Resume' : 'Pause'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws the 21 MediaPipe hand landmarks and the standard hand skeleton on
/// top of the camera preview — a debug/alignment overlay (see
/// [MediaPipeService.lastLandmarks]) for checking whether detected
/// landmarks visually line up with actual hand position, and a visual
/// nicety besides. Android/MediaPipe-pipeline only; never constructed when
/// [_RecognitionScreenState._lastLandmarks] is null (CNN pipeline, or no
/// hand currently detected).
///
/// [Landmark.x]/[Landmark.y] are normalized [0,1] against the *upright*
/// image MediaPipe actually ran on, not the raw sensor buffer — multiplying
/// by [size] here assumes that matches the same upright dimensions the
/// camera preview itself is displayed at (see the width/height swap on the
/// preview's SizedBox). If points come out visibly offset/rotated from the
/// real hand on screen, that assumption is the first thing to check.
class _LandmarkPainter extends CustomPainter {
  final List<Landmark> landmarks;
  final Color color;

  _LandmarkPainter(this.landmarks, this.color);

  /// Standard MediaPipe hand skeleton connections, as (start, end) landmark
  /// index pairs — wrist(0), thumb(1-4), index(5-8), middle(9-12),
  /// ring(13-16), pinky(17-20). See mediapipe_service.dart's doc comment
  /// for the full index-to-joint mapping.
  static const _connections = [
    [0, 1], [1, 2], [2, 3], [3, 4], // thumb
    [0, 5], [5, 6], [6, 7], [7, 8], // index
    [5, 9], [9, 10], [10, 11], [11, 12], // middle
    [9, 13], [13, 14], [14, 15], [15, 16], // ring
    [13, 17], [17, 18], [18, 19], [19, 20], // pinky
    [0, 17], // palm base
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.length < 21) return;
    final points = [
      for (final lm in landmarks) Offset(lm.x * size.width, lm.y * size.height),
    ];

    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (final pair in _connections) {
      canvas.drawLine(points[pair[0]], points[pair[1]], linePaint);
    }

    final jointPaint = Paint()..color = Colors.white;
    final wristPaint = Paint()..color = Colors.redAccent;
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(
        points[i],
        i == 0 ? 7 : 4,
        i == 0 ? wristPaint : jointPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LandmarkPainter oldDelegate) =>
      !identical(oldDelegate.landmarks, landmarks) ||
      oldDelegate.color != color;
}
