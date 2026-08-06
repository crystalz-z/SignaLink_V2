import 'dart:async';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:camera_windows/camera_windows.dart';
import 'package:flutter/foundation.dart' show compute, kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hand_landmarker/hand_landmarker.dart' show Landmark;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_status_colors.dart';
import '../../models/settings_models.dart';
import '../../providers/captured_frames_provider.dart';
import '../../providers/current_word_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/letter_capture_log_provider.dart';
import '../../providers/recognition_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/frame_inference_isolate.dart' show encodePreviewJpeg;
import '../../services/recognition_router.dart';
import '../../services/recognition_service.dart' show FrameRecognition;
import '../../widgets/app_bottom_nav.dart';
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

  // Was 250ms — too aggressive for budget hardware (e.g. Exynos 850-class
  // devices): the camera stream, inference, and UI were all competing for
  // the same limited CPU, showing up as visible preview lag. 600ms still
  // feels responsive for a sustained-hold gesture gate (the hold itself
  // takes 1.5s) while cutting inference frequency by more than half.
  static const _inferenceThrottle = Duration(milliseconds: 600);
  static const _captureSustainDuration = Duration(milliseconds: 1500);
  // How long a single off-class/low-confidence frame is tolerated before
  // the streak actually resets — one noisy inference cycle (~250ms) was
  // enough to zero out an otherwise-solid 1.5s hold.
  static const _flickerGrace = Duration(milliseconds: 400);

  CameraController? _controller;
  bool _busy = false;
  bool _initializing = true;
  DateTime? _lastInferenceAt;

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

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await _recognitionService.load();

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
      ref.read(recognitionProvider.notifier).setError(_friendlyError(e));
      setState(() => _initializing = false);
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

  /// Maps the Settings screen's Camera Quality choice to the `camera`
  /// plugin's resolution enum.
  ResolutionPreset _resolutionFor(CameraQuality quality) => switch (quality) {
    CameraQuality.sd => ResolutionPreset.low,
    CameraQuality.hd => ResolutionPreset.high,
    CameraQuality.fhd => ResolutionPreset.veryHigh,
  };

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
      return controller;
    } catch (e) {
      // Dispose the failed attempt's native camera engine before trying the
      // next candidate — otherwise its still-live resources can interfere
      // with initializing the next camera in the same process.
      await controller.dispose();
      rethrow;
    }
  }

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

  /// The spelled-word card: shows the letters captured so far as live text
  /// (not just the thumbnail strip), with actions to save the finished word
  /// to History or clear it and start over. Reads/writes
  /// [currentWordProvider], which [_handleLockedInLetter] updates as
  /// letters/del/space lock in.
  Widget _buildCurrentWordCard(
    BuildContext context,
    ThemeData theme,
    double cardPadding,
  ) {
    final currentWord = ref.watch(currentWordProvider);
    final hasContent = !currentWord.isEmpty;

    void saveWord() {
      ref
          .read(historyProvider.notifier)
          .add(currentWord.text, currentWord.averageConfidence ?? 0.0);
      ref.read(currentWordProvider.notifier).clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Word saved to History')));
    }

    void clearWord() => ref.read(currentWordProvider.notifier).clear();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CURRENT WORD',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: hasContent ? clearWord : null,
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Clear word',
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    onPressed: hasContent ? saveWord : null,
                    icon: const Icon(Icons.check_circle_rounded),
                    tooltip: 'Save word to History',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hasContent ? currentWord.text : 'Start signing to spell a word…',
            style: hasContent
                ? theme.textTheme.headlineMedium
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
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
    final threshold = ref.read(settingsProvider).sensitivity.confidenceThreshold;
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
      if (controller.value.isStreamingImages) {
        controller.stopImageStream();
      }
      controller.dispose();
    }
    _recognitionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(recognitionProvider);
    final result = state.result;
    final controller = _controller;
    final cameraReady = controller != null && controller.value.isInitialized;
    final capturedFrames = ref.watch(capturedFramesProvider);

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('ASL Recognition'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _buildLiveBadge(context, state.isPaused)),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenPadding),
          child: Column(
            children: [
              // Camera and the content below it are both given a bounded
              // share of the available height (flex) rather than letting
              // the content below size itself naturally and unboundedly:
              // with the old plain-Column layout, the predicted-letter
              // card, Captured Signs strip, and buttons could together
              // exceed the screen height with nothing to absorb the
              // overflow. Now the bottom section scrolls internally
              // instead, so it can never overflow the screen no matter how
              // much is visible at once.
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.cameraBackdrop,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: cameraReady
                          ? FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: controller.value.previewSize?.height,
                                height: controller.value.previewSize?.width,
                                // The landmark overlay is a sibling *inside*
                                // this same SizedBox/FittedBox, not stacked
                                // on top of it from outside — that way it
                                // gets scaled and cropped by the exact same
                                // cover-fit transform as CameraPreview
                                // itself, so painting landmarks with plain
                                // [0,1]-normalized coordinates × this
                                // SizedBox's own size lines up correctly
                                // without having to reimplement the cover
                                // math by hand.
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CameraPreview(controller),
                                    if (_lastLandmarks != null)
                                      CustomPaint(
                                        painter: _LandmarkPainter(
                                          _lastLandmarks!,
                                          colorScheme.primary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            )
                          : Center(
                              child: _initializing
                                  ? const CircularProgressIndicator()
                                  : Icon(
                                      Icons.videocam_off_rounded,
                                      color: Colors.white.withValues(
                                        alpha: 0.25,
                                      ),
                                      size: 64,
                                    ),
                            ),
                    ),
                    Positioned.fill(
                      child: CornerGuides(
                        color: colorScheme.primary.withValues(alpha: 0.9),
                      ),
                    ),
                    if (state.isPaused)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(24),
                          ),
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
              const SizedBox(height: 16),

              Expanded(
                flex: 4,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (result != null)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(cardPadding),
                          decoration: BoxDecoration(
                            color: theme.cardTheme.color,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: letterBoxSize,
                                    height: letterBoxSize,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        result.letter,
                                        maxLines: 1,
                                        style: theme.textTheme.headlineLarge
                                            ?.copyWith(
                                              color: colorScheme.primary,
                                            ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: isCompact ? 10 : 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                              const SizedBox(height: 16),
                              ConfidenceBar(confidence: result.confidence),
                            ],
                          ),
                        )
                      else
                        Container(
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
                        ),

                      const SizedBox(height: 16),
                      _buildCurrentWordCard(context, theme, cardPadding),

                      if (capturedFrames.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'CAPTURED SIGNS',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.textTheme.labelMedium?.color
                                ?.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 10),
                        CapturedFrameStrip(frames: capturedFrames),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Learn Signs used to live here too, but it's already reachable
              // from the bottom nav bar — duplicating it here just crowded a
              // screen that's already tight on narrower devices (see the
              // 720px-wide-class layout fixes above).
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _togglePause,
                  icon: Icon(
                    state.isPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                  ),
                  label: Text(state.isPaused ? 'Resume' : 'Pause'),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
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
      for (final lm in landmarks)
        Offset(lm.x * size.width, lm.y * size.height),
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
      canvas.drawCircle(points[i], i == 0 ? 7 : 4, i == 0 ? wristPaint : jointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LandmarkPainter oldDelegate) =>
      !identical(oldDelegate.landmarks, landmarks) || oldDelegate.color != color;
}
