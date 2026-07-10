import 'dart:typed_data';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import '../lottie_plus.dart';
import 'core/composition.dart';
import 'l.dart';
import 'lottie_builder.dart';
import 'interaction/gesture.dart';
import 'interaction/gesture_controller.dart';
import 'devtools/lottie_devtools.dart';
import 'interaction/marker_playback.dart';
import 'prefetch.dart';
import 'providers/lottie_provider.dart';

/// A widget to display a loaded [LottieComposition].
/// The [controller] property allows to specify a custom AnimationController that
/// will drive the animation. If [controller] is null, the animation will play
/// automatically and the behavior could be adjusted with the properties [animate],
/// [repeat] and [reverse].
class Lottie extends StatefulWidget {
  /// The cache instance for recently loaded Lottie compositions.
  static LottieCache get cache => sharedLottieCache;

  /// The installed smart cache, if [SmartCache.install] has been called.
  static SmartCache? get smartCache => SmartCache.instance;

  /// Prefetches network animations for faster display and offline replay.
  static Future<void> prefetchNetwork(
    Iterable<String> urls, {
    http.Client? client,
    Map<String, String>? headers,
    LottieDecoder? decoder,
  }) {
    return LottiePrefetch.network(
      urls,
      client: client,
      headers: headers,
      decoder: decoder,
    );
  }

  /// Returns whether a network animation is cached locally.
  static Future<bool> isNetworkCached(String url) {
    return LottiePrefetch.isNetworkAvailable(url);
  }

  const Lottie({
    super.key,
    required this.composition,
    this.controller,
    this.interaction,
    this.gesture,
    this.width,
    this.height,
    this.alignment,
    this.fit,
    bool? animate,
    this.frameRate,
    bool? repeat,
    bool? reverse,
    this.delegates,
    this.theme,
    this.options,
    bool? addRepaintBoundary,
    this.filterQuality,
    this.renderCache,
    this.onMarkerReached,
    this.onLoopComplete,
  }) : animate = animate ?? true,
       reverse = reverse ?? false,
       repeat = repeat ?? true,
       addRepaintBoundary = addRepaintBoundary ?? true;

  /// Creates a widget that displays an [LottieComposition] obtained from an [AssetBundle].
  static LottieBuilder asset(
    String name, {
    Animation<double>? controller,
    Interaction? interaction,
    LottieGesture? gesture,
    bool? animate,
    FrameRate? frameRate,
    bool? repeat,
    bool? reverse,
    LottieDelegates? delegates,
    LottieTheme? theme,
    LottieOptions? options,
    void Function(LottieComposition)? onLoaded,
    LottieImageProviderFactory? imageProviderFactory,
    Key? key,
    AssetBundle? bundle,
    LottieFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    double? width,
    double? height,
    BoxFit? fit,
    AlignmentGeometry? alignment,
    String? package,
    bool? addRepaintBoundary,
    FilterQuality? filterQuality,
    WarningCallback? onWarning,
    LottieDecoder? decoder,
    RenderCache? renderCache,
    bool? backgroundLoading,
    LottieAnimation? animation,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepStart,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepComplete,
    VoidCallback? onAnimationComplete,
    MarkerController? markerController,
    void Function(String markerName)? onMarkerReached,
    VoidCallback? onLoopComplete,
    VoidCallback? onSegmentFinished,
    String? analyticsId,
    LottieAnalyticsCallback? onAnalyticsEvent,
  }) => LottieBuilder.asset(
    name,
    controller: controller,
    interaction: interaction,
    gesture: gesture,
    frameRate: frameRate,
    animate: animate,
    repeat: repeat,
    reverse: reverse,
    delegates: delegates,
    theme: theme,
    options: options,
    imageProviderFactory: imageProviderFactory,
    onLoaded: onLoaded,
    key: key,
    bundle: bundle,
    frameBuilder: frameBuilder,
    errorBuilder: errorBuilder,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    package: package,
    addRepaintBoundary: addRepaintBoundary,
    filterQuality: filterQuality,
    onWarning: onWarning,
    decoder: decoder,
    renderCache: renderCache,
    backgroundLoading: backgroundLoading,
    animation: animation,
    onLottieAnimationStepStart: onLottieAnimationStepStart,
    onLottieAnimationStepComplete: onLottieAnimationStepComplete,
    onAnimationComplete: onAnimationComplete,
    markerController: markerController,
    onMarkerReached: onMarkerReached,
    onLoopComplete: onLoopComplete,
    onSegmentFinished: onSegmentFinished,
    analyticsId: analyticsId,
    onAnalyticsEvent: onAnalyticsEvent,
  );

  /// Creates a widget that displays an [LottieComposition] obtained from a [File].
  static LottieBuilder file(
    Object file, {
    Animation<double>? controller,
    Interaction? interaction,
    LottieGesture? gesture,
    FrameRate? frameRate,
    bool? animate,
    bool? repeat,
    bool? reverse,
    LottieDelegates? delegates,
    LottieTheme? theme,
    LottieOptions? options,
    LottieImageProviderFactory? imageProviderFactory,
    void Function(LottieComposition)? onLoaded,
    Key? key,
    LottieFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    double? width,
    double? height,
    BoxFit? fit,
    AlignmentGeometry? alignment,
    bool? addRepaintBoundary,
    FilterQuality? filterQuality,
    WarningCallback? onWarning,
    LottieDecoder? decoder,
    RenderCache? renderCache,
    bool? backgroundLoading,
    LottieAnimation? animation,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepStart,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepComplete,
    VoidCallback? onAnimationComplete,
    MarkerController? markerController,
    void Function(String markerName)? onMarkerReached,
    VoidCallback? onLoopComplete,
    VoidCallback? onSegmentFinished,
    String? analyticsId,
    LottieAnalyticsCallback? onAnalyticsEvent,
  }) => LottieBuilder.file(
    file,
    controller: controller,
    interaction: interaction,
    gesture: gesture,
    frameRate: frameRate,
    animate: animate,
    repeat: repeat,
    reverse: reverse,
    delegates: delegates,
    theme: theme,
    options: options,
    imageProviderFactory: imageProviderFactory,
    onLoaded: onLoaded,
    key: key,
    frameBuilder: frameBuilder,
    errorBuilder: errorBuilder,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    addRepaintBoundary: addRepaintBoundary,
    filterQuality: filterQuality,
    onWarning: onWarning,
    decoder: decoder,
    renderCache: renderCache,
    backgroundLoading: backgroundLoading,
    animation: animation,
    onLottieAnimationStepStart: onLottieAnimationStepStart,
    onLottieAnimationStepComplete: onLottieAnimationStepComplete,
    onAnimationComplete: onAnimationComplete,
    markerController: markerController,
    onMarkerReached: onMarkerReached,
    onLoopComplete: onLoopComplete,
    onSegmentFinished: onSegmentFinished,
    analyticsId: analyticsId,
    onAnalyticsEvent: onAnalyticsEvent,
  );

  /// Creates a widget that displays an [LottieComposition] obtained from a [Uint8List].
  static LottieBuilder memory(
    Uint8List bytes, {
    Animation<double>? controller,
    Interaction? interaction,
    LottieGesture? gesture,
    FrameRate? frameRate,
    bool? animate,
    bool? repeat,
    bool? reverse,
    LottieDelegates? delegates,
    LottieTheme? theme,
    LottieOptions? options,
    LottieImageProviderFactory? imageProviderFactory,
    void Function(LottieComposition)? onLoaded,
    Key? key,
    LottieFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    double? width,
    double? height,
    BoxFit? fit,
    AlignmentGeometry? alignment,
    bool? addRepaintBoundary,
    FilterQuality? filterQuality,
    WarningCallback? onWarning,
    LottieDecoder? decoder,
    RenderCache? renderCache,
    bool? backgroundLoading,
    LottieAnimation? animation,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepStart,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepComplete,
    VoidCallback? onAnimationComplete,
    MarkerController? markerController,
    void Function(String markerName)? onMarkerReached,
    VoidCallback? onLoopComplete,
    VoidCallback? onSegmentFinished,
    String? analyticsId,
    LottieAnalyticsCallback? onAnalyticsEvent,
  }) => LottieBuilder.memory(
    bytes,
    controller: controller,
    interaction: interaction,
    gesture: gesture,
    frameRate: frameRate,
    animate: animate,
    repeat: repeat,
    reverse: reverse,
    delegates: delegates,
    theme: theme,
    options: options,
    imageProviderFactory: imageProviderFactory,
    onLoaded: onLoaded,
    key: key,
    frameBuilder: frameBuilder,
    errorBuilder: errorBuilder,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    addRepaintBoundary: addRepaintBoundary,
    filterQuality: filterQuality,
    onWarning: onWarning,
    decoder: decoder,
    renderCache: renderCache,
    backgroundLoading: backgroundLoading,
    animation: animation,
    onLottieAnimationStepStart: onLottieAnimationStepStart,
    onLottieAnimationStepComplete: onLottieAnimationStepComplete,
    onAnimationComplete: onAnimationComplete,
    markerController: markerController,
    onMarkerReached: onMarkerReached,
    onLoopComplete: onLoopComplete,
    onSegmentFinished: onSegmentFinished,
    analyticsId: analyticsId,
    onAnalyticsEvent: onAnalyticsEvent,
  );

  /// Creates a widget that displays an [LottieComposition] obtained from the network.
  static LottieBuilder network(
    String url, {
    http.Client? client,
    Map<String, String>? headers,
    Animation<double>? controller,
    Interaction? interaction,
    LottieGesture? gesture,
    FrameRate? frameRate,
    bool? animate,
    bool? repeat,
    bool? reverse,
    LottieDelegates? delegates,
    LottieTheme? theme,
    LottieOptions? options,
    LottieImageProviderFactory? imageProviderFactory,
    void Function(LottieComposition)? onLoaded,
    Key? key,
    LottieFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    double? width,
    double? height,
    BoxFit? fit,
    AlignmentGeometry? alignment,
    bool? addRepaintBoundary,
    FilterQuality? filterQuality,
    WarningCallback? onWarning,
    LottieDecoder? decoder,
    RenderCache? renderCache,
    bool? backgroundLoading,
    LottieAnimation? animation,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepStart,
    void Function(int index, LottieAnimationStep step)? onLottieAnimationStepComplete,
    VoidCallback? onAnimationComplete,
    MarkerController? markerController,
    void Function(String markerName)? onMarkerReached,
    VoidCallback? onLoopComplete,
    VoidCallback? onSegmentFinished,
    String? analyticsId,
    LottieAnalyticsCallback? onAnalyticsEvent,
  }) => LottieBuilder.network(
    url,
    client: client,
    headers: headers,
    backgroundLoading: backgroundLoading,
    controller: controller,
    interaction: interaction,
    gesture: gesture,
    frameRate: frameRate,
    animate: animate,
    repeat: repeat,
    reverse: reverse,
    delegates: delegates,
    theme: theme,
    options: options,
    imageProviderFactory: imageProviderFactory,
    onLoaded: onLoaded,
    key: key,
    frameBuilder: frameBuilder,
    errorBuilder: errorBuilder,
    width: width,
    height: height,
    fit: fit,
    alignment: alignment,
    addRepaintBoundary: addRepaintBoundary,
    filterQuality: filterQuality,
    onWarning: onWarning,
    decoder: decoder,
    renderCache: renderCache,
    animation: animation,
    onLottieAnimationStepStart: onLottieAnimationStepStart,
    onLottieAnimationStepComplete: onLottieAnimationStepComplete,
    onAnimationComplete: onAnimationComplete,
    markerController: markerController,
    onMarkerReached: onMarkerReached,
    onLoopComplete: onLoopComplete,
    onSegmentFinished: onSegmentFinished,
    analyticsId: analyticsId,
    onAnalyticsEvent: onAnalyticsEvent,
  );

  /// The Lottie composition to animate.
  /// It could be parsed asynchronously with `LottieComposition.fromBytes`.
  final LottieComposition? composition;

  /// The animation controller to animate the Lottie animation.
  /// If null, a controller is automatically created by this class and is configured
  /// with the properties [animate], [reverse]
  final Animation<double>? controller;

  /// Built-in user input that drives the animation progress without requiring
  /// caller-managed controller code.
  ///
  /// When provided, this takes precedence over the automatic animation settings.
  final Interaction? interaction;

  /// Built-in gesture controller for drag, fling, and bounce interactions.
  ///
  /// When provided, this takes precedence over [interaction].
  final LottieGesture? gesture;

  /// The number of frames per second to render.
  /// Use `FrameRate.composition` to use the original frame rate of the Lottie composition (default)
  /// Use `FrameRate.max` to advance the animation progression at every frame.
  ///
  /// The advantage of using a low frame rate is to preserve the device battery
  /// by doing less rendering work.
  final FrameRate? frameRate;

  /// If no controller is specified, this value indicate whether or not the
  /// Lottie animation should be played automatically (default to true).
  /// If there is an animation controller specified, this property has no effect.
  ///
  /// See [repeat] to control whether the animation should repeat.
  final bool animate;

  /// Specify that the automatic animation should repeat in a loop (default to true).
  /// The property has no effect if [animate] is false or [controller] is not null.
  final bool repeat;

  /// Specify that the automatic animation should repeat in a loop in a "reverse"
  /// mode (go from start to end and then continuously from end to start).
  /// It default to false.
  /// The property has no effect if [animate] is false, [repeat] is false or [controller] is not null.
  final bool reverse;

  /// If non-null, requires the composition to have this width.
  ///
  /// If null, the composition will pick a size that best preserves its intrinsic
  /// aspect ratio.
  final double? width;

  /// If non-null, require the composition to have this height.
  ///
  /// If null, the composition will pick a size that best preserves its intrinsic
  /// aspect ratio.
  final double? height;

  /// How to inscribe the Lottie composition into the space allocated during layout.
  final BoxFit? fit;

  /// How to align the composition within its bounds.
  ///
  /// The alignment aligns the given position in the image to the given position
  /// in the layout bounds. For example, an [Alignment] alignment of (-1.0,
  /// -1.0) aligns the image to the top-left corner of its layout bounds, while a
  /// [Alignment] alignment of (1.0, 1.0) aligns the bottom right of the
  /// image with the bottom right corner of its layout bounds. Similarly, an
  /// alignment of (0.0, 1.0) aligns the bottom middle of the image with the
  /// middle of the bottom edge of its layout bounds.
  ///
  /// Defaults to [Alignment.center].
  ///
  /// See also:
  ///
  ///  * [Alignment], a class with convenient constants typically used to
  ///    specify an [AlignmentGeometry].
  ///  * [AlignmentDirectional], like [Alignment] for specifying alignments
  ///    relative to text direction.
  final AlignmentGeometry? alignment;

  /// A group of callbacks to further customize the lottie animation.
  /// - A [text] delegate to dynamically change some text displayed in the animation
  /// - A value callback to change the properties of the animation at runtime.
  /// - A text style factory to map between a font family specified in the animation
  ///   and the font family in your assets.
  final LottieDelegates? delegates;

  /// Applies a runtime color system for fills, strokes, gradients, and shadows.
  final LottieTheme? theme;

  /// Some options to enable/disable some feature of Lottie
  /// - enableMergePaths: Enable merge path support
  /// - enableApplyingOpacityToLayers: Enable layer-level opacity
  final LottieOptions? options;

  /// Indicate to automatically add a `RepaintBoundary` widget around the animation.
  /// This allows to optimize the app performance by isolating the animation in its
  /// own `Layer`.
  ///
  /// This property is `true` by default.
  final bool addRepaintBoundary;

  /// The quality of the image layer. See [FilterQuality]
  /// [FilterQuality.high] is highest quality but slowest.
  ///
  /// Defaults to [FilterQuality.low]
  final FilterQuality? filterQuality;

  /// {@template lottie.renderCache}
  /// Opt-in to a special render mode where the frames of the animation are
  /// lazily rendered and kept in a cache.
  /// Subsequent runs of the animation will be cheaper to render.
  ///
  /// This is useful is the animation is complex and can consume lot of energy
  /// from the battery.
  /// This will trade an excessive CPU usage for an increase memory usage.
  /// The main use-case is a short and small (size on the screen) animation that is
  /// played repeatedly.
  ///
  /// There are 2 kinds of caches:
  /// - [RenderCache.raster]: keep the frame rasterized in the cache (as [dart:ui.Image]).
  ///   Subsequent runs of the animation are very cheap for both the CPU and GPU but it takes
  ///   a lot of memory (rendered_width * rendered_height * frame_rate * duration_of_the_animation).
  ///   This should only be used for very short and very small animations.
  /// - [RenderCache.drawingCommands]: keep the frame as a list of graphical operations ([dart:ui.Picture]).
  ///   Subsequent runs of the animation are cheaper for the CPU but not for the GPU.
  ///   Memory usage is a lot lower than RenderCache.raster.
  ///
  /// The render cache is managed internally and will release the memory once the
  /// animation disappear. The cache is shared between all animations.

  /// Any change in the configuration of the animation (delegates, frame rate etc...)
  /// will clear the cache entry.
  /// For RenderCache.raster, any change in the size will invalidate the cache entry. The cache
  /// use the final size visible on the screen (with all transforms applied).
  ///
  /// In order to not exceed the memory limit of a device, the raster cache is constrained
  /// to maximum 50MB. After that, animations are not cached anymore.
  /// {@endtemplate}
  final RenderCache? renderCache;

  /// Called when playback enters a new marker region.
  final void Function(String markerName)? onMarkerReached;

  /// Called when an animation loop completes.
  final VoidCallback? onLoopComplete;

  static bool get traceEnabled => L.traceEnabled;
  static set traceEnabled(bool enabled) {
    L.traceEnabled = enabled;
  }

  @override
  State<Lottie> createState() => _LottieState();
}

class _LottieState extends State<Lottie> with TickerProviderStateMixin {
  late AnimationController _autoAnimation;
  late AnimationController _interactionAnimation;
  LottieGestureController? _gestureController;
  ScrollPosition? _scrollPosition;
  double _pinchStartProgress = 0.0;
  LottieDevToolsHandle? _devToolsHandle;
  Duration _baseAnimationDuration = const Duration(seconds: 1);
  String? _lastMarker;
  double _lastProgress = 0.0;
  var _tracksProgressEvents = false;

  @override
  void initState() {
    super.initState();

    _autoAnimation = AnimationController(
      vsync: this,
      duration: widget.composition?.duration ?? const Duration(seconds: 1),
    );
    _interactionAnimation = AnimationController(
      vsync: this,
      duration: widget.composition?.duration ?? const Duration(seconds: 1),
    );
    _baseAnimationDuration =
        widget.composition?.duration ?? const Duration(seconds: 1);
    _syncGestureController();
    _updateAutoAnimation();
    _initDevTools();
    _autoAnimation.addListener(_syncDevToolsProgress);
    _interactionAnimation.addListener(_syncDevToolsProgress);
    _updateProgressEventTracking();
  }

  void _updateProgressEventTracking() {
    final shouldTrack =
        widget.onMarkerReached != null || widget.onLoopComplete != null;
    if (shouldTrack == _tracksProgressEvents) {
      return;
    }
    _tracksProgressEvents = shouldTrack;
    if (shouldTrack) {
      _progressAnimation.addListener(_trackProgressEvents);
    } else {
      _progressAnimation.removeListener(_trackProgressEvents);
    }
  }

  void _trackProgressEvents() {
    final composition = widget.composition;
    if (composition == null) {
      return;
    }

    final progress = _progressAnimation.value;
    if (widget.onLoopComplete != null && _lastProgress > 0.9 && progress < 0.1) {
      widget.onLoopComplete!();
    }
    _lastProgress = progress;

    if (widget.onMarkerReached == null) {
      return;
    }

    final marker = LottieMarkerPlayback.markerAt(composition, progress);
    final markerName = marker?.name;
    if (markerName != null && markerName != _lastMarker) {
      _lastMarker = markerName;
      widget.onMarkerReached!(markerName);
    } else if (markerName == null) {
      _lastMarker = null;
    }
  }

  void _initDevTools() {
    if (!LottieDevTools.isSupported) {
      return;
    }
    LottieDevTools.ensureInitialized();
    _devToolsHandle = LottieDevToolsRegistry.instance.register(
      debugLabel: _devToolsLabel,
      onScrub: _applyDevToolsScrub,
      onPlaybackSpeedChanged: _applyPlaybackSpeed,
    );
    _syncDevToolsProgress();
  }

  String get _devToolsLabel {
    final composition = widget.composition;
    if (composition == null) {
      return 'Lottie';
    }
    final width = composition.bounds.width.round();
    final height = composition.bounds.height.round();
    return 'Lottie ${width}x$height';
  }

  AnimationController? get _devToolsAnimationController {
    final external = widget.controller;
    if (external != null) {
      if (external is AnimationController) {
        return external;
      }
      return null;
    }
    if (_usesGestureInput) {
      return _gestureController?.controller;
    }
    if (_usesLegacyInteraction) {
      return _interactionAnimation;
    }
    return _autoAnimation;
  }

  void _applyDevToolsScrub(double progress) {
    _devToolsAnimationController?.value = progress;
  }

  void _applyPlaybackSpeed(double speed) {
    final handle = _devToolsHandle;
    if (handle == null) {
      return;
    }
    handle.playbackSpeed = speed;
    final baseDuration = widget.composition?.duration ?? _baseAnimationDuration;
    _baseAnimationDuration = baseDuration;
    final scaled = Duration(
      microseconds: (baseDuration.inMicroseconds / speed).round(),
    );
    if (widget.controller == null &&
        !_usesGestureInput &&
        widget.interaction == null) {
      _autoAnimation.duration = scaled;
    }
  }

  void _syncDevToolsProgress() {
    final handle = _devToolsHandle;
    if (handle == null) {
      return;
    }
    LottieDevToolsRegistry.instance.updateHandle(
      handle,
      composition: widget.composition,
      delegates: LottieTheme.merge(widget.theme, widget.delegates),
      progress: _progressAnimation.value,
      debugLabel: _devToolsLabel,
    );
  }

  void _syncGestureController() {
    final gesture = widget.gesture;
    if (gesture == null) {
      _gestureController?.dispose();
      _gestureController = null;
      return;
    }

    final duration = widget.composition?.duration ?? const Duration(seconds: 1);
    final existing = _gestureController;
    if (existing == null) {
      _gestureController = LottieGestureController(
        vsync: this,
        gesture: gesture,
        duration: duration,
      );
      _gestureController!.controller.addListener(_syncDevToolsProgress);
      return;
    }

    existing.updateDuration(duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateScrollListener();
  }

  @override
  void didUpdateWidget(Lottie oldWidget) {
    super.didUpdateWidget(oldWidget);

    _autoAnimation.duration =
        widget.composition?.duration ?? const Duration(seconds: 1);
    _interactionAnimation.duration =
        widget.composition?.duration ?? const Duration(seconds: 1);
    _baseAnimationDuration =
        widget.composition?.duration ?? const Duration(seconds: 1);
    if (oldWidget.gesture != widget.gesture) {
      _gestureController?.controller.removeListener(_syncDevToolsProgress);
      _gestureController?.dispose();
      _gestureController = null;
    }
    _syncGestureController();
    _updateAutoAnimation();
    _updateProgressEventTracking();
    if (oldWidget.interaction != widget.interaction) {
      _updateScrollListener();
    }
  }

  bool get _usesGestureInput => widget.gesture != null;

  bool get _usesLegacyInteraction =>
      widget.interaction != null && !_usesGestureInput;

  void _updateAutoAnimation() {
    _autoAnimation.stop();

    if (widget.animate &&
        widget.controller == null &&
        !_usesGestureInput &&
        widget.interaction == null) {
      if (widget.repeat) {
        _autoAnimation.repeat(reverse: widget.reverse);
      } else {
        _autoAnimation.forward();
      }
    }
  }

  void _updateScrollListener() {
    final scrollPosition =
        widget.interaction == Interaction.scroll
            ? Scrollable.maybeOf(context)?.position
            : null;

    if (_scrollPosition == scrollPosition) {
      _updateFromScrollPosition();
      return;
    }

    _scrollPosition?.removeListener(_updateFromScrollPosition);
    _scrollPosition = scrollPosition;
    _scrollPosition?.addListener(_updateFromScrollPosition);
    _updateFromScrollPosition();
  }

  void _updateFromScrollPosition() {
    final position = _scrollPosition;
    if (position == null ||
        !position.hasPixels ||
        !position.hasContentDimensions) {
      return;
    }

    final range = position.maxScrollExtent - position.minScrollExtent;
    if (range <= 0) {
      _setInteractionProgress(0.0);
      return;
    }

    _setInteractionProgress(
      (position.pixels - position.minScrollExtent) / range,
    );
  }

  void _setInteractionProgress(double value) {
    _interactionAnimation.value = value.clamp(0.0, 1.0);
  }

  Size _interactionSize(BoxConstraints constraints) {
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : 0.0;
    final height = constraints.hasBoundedHeight ? constraints.maxHeight : 0.0;
    return Size(width, height);
  }

  void _updateDragProgress(Offset localPosition, Size size) {
    if (size.width <= 0 && size.height <= 0) {
      return;
    }

    final value =
        size.height > size.width && size.height > 0
            ? localPosition.dy / size.height
            : localPosition.dx / size.width;
    _setInteractionProgress(value);
  }

  void _updateSwipeProgress(Offset localPosition, Size size) {
    if (size.width <= 0) {
      return;
    }
    _setInteractionProgress(localPosition.dx / size.width);
  }

  void _settleSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    final target =
        velocity == 0.0
            ? (_interactionAnimation.value >= 0.5 ? 1.0 : 0.0)
            : (velocity > 0.0 ? 1.0 : 0.0);
    _interactionAnimation.animateTo(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  Widget _wrapWithGesture(Widget child) {
    final gesture = widget.gesture;
    final controller = _gestureController;
    if (gesture == null || controller == null) {
      return child;
    }

    return LottieGestureDetector(
      gesture: gesture,
      onPanDown: (details, size) {
        controller.handlePanDown(details.localPosition, size);
      },
      onPanUpdate: (details, size) {
        controller.handlePanUpdate(details.localPosition, size);
      },
      onPanEnd: (details, size) {
        controller.handlePanEnd(details, size);
      },
      child: child,
    );
  }

  Widget _wrapWithInteraction(Widget child) {
    if (_usesGestureInput) {
      return child;
    }

    final interaction = widget.interaction;
    if (interaction == null) {
      return child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = _interactionSize(constraints);

        switch (interaction) {
          case Interaction.drag:
            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanDown: (details) {
                _updateDragProgress(details.localPosition, size);
              },
              onPanUpdate: (details) {
                _updateDragProgress(details.localPosition, size);
              },
              child: child,
            );
          case Interaction.scroll:
            return Listener(
              onPointerSignal: (event) {
                if (event is PointerScrollEvent && size.height > 0) {
                  _setInteractionProgress(
                    _interactionAnimation.value +
                        event.scrollDelta.dy / size.height,
                  );
                }
              },
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  final metrics = notification.metrics;
                  final range =
                      metrics.maxScrollExtent - metrics.minScrollExtent;
                  if (range > 0) {
                    _setInteractionProgress(
                      (metrics.pixels - metrics.minScrollExtent) / range,
                    );
                  }
                  return false;
                },
                child: child,
              ),
            );
          case Interaction.swipe:
            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragDown: (details) {
                _updateSwipeProgress(details.localPosition, size);
              },
              onHorizontalDragUpdate: (details) {
                _updateSwipeProgress(details.localPosition, size);
              },
              onHorizontalDragEnd: _settleSwipe,
              child: child,
            );
          case Interaction.pinch:
            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onScaleStart: (_) {
                _pinchStartProgress = _interactionAnimation.value;
              },
              onScaleUpdate: (details) {
                _setInteractionProgress(
                  _pinchStartProgress + details.scale - 1.0,
                );
              },
              child: child,
            );
        }
      },
    );
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_updateFromScrollPosition);
    _gestureController?.controller.removeListener(_syncDevToolsProgress);
    _gestureController?.dispose();
    _autoAnimation.removeListener(_syncDevToolsProgress);
    _interactionAnimation.removeListener(_syncDevToolsProgress);
    if (_tracksProgressEvents) {
      _progressAnimation.removeListener(_trackProgressEvents);
    }
    final handle = _devToolsHandle;
    if (handle != null) {
      LottieDevToolsRegistry.instance.unregister(handle);
    }
    _interactionAnimation.dispose();
    _autoAnimation.dispose();
    super.dispose();
  }

  Animation<double> get _progressAnimation {
    if (_usesGestureInput) {
      return _gestureController!.animation;
    }
    if (_usesLegacyInteraction) {
      return _interactionAnimation;
    }
    return widget.controller ?? _autoAnimation;
  }

  @override
  Widget build(BuildContext context) {
    Widget child = AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, _) {
        return RawLottie(
          composition: widget.composition,
          delegates: LottieTheme.merge(widget.theme, widget.delegates),
          options: widget.options,
          progress: _progressAnimation.value,
          frameRate: widget.frameRate,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: widget.alignment,
          filterQuality: widget.filterQuality,
          renderCache: widget.renderCache,
          devToolsHandle: _devToolsHandle,
        );
      },
    );

    if (widget.addRepaintBoundary) {
      child = RepaintBoundary(child: child);
    }

    return _wrapWithGesture(_wrapWithInteraction(child));
  }
}
