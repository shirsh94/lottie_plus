import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'core/composition.dart';
import 'core/frame_rate.dart';
import 'lottie_builder.dart';
import 'theme/delegates.dart';
import 'theme/theme.dart';
import 'options.dart';
import 'providers/asset_provider.dart';
import 'providers/file_provider.dart';
import 'providers/load_image.dart';
import 'providers/lottie_provider.dart';
import 'providers/memory_provider.dart';
import 'providers/network_provider.dart';
import 'core/render_cache.dart';

/// Controls a [Composer] imperatively.
class ComposerController extends ChangeNotifier {
  ComposerController({this.initialIndex = 0})
    : assert(initialIndex >= 0),
      _index = initialIndex;

  final int initialIndex;
  int _index;

  /// Index of the active base clip in [Composer.children].
  int get index => _index;

  /// Whether every clip in the composition has finished.
  bool get isComplete => _complete;
  bool _complete = false;

  void _bind(void Function() onChange) {
    _onChange = onChange;
  }

  void _unbind() {
    _onChange = null;
  }

  void _setIndex(int index, {bool complete = false}) {
    _index = index;
    _complete = complete;
    notifyListeners();
  }

  void _setComplete(bool complete) {
    _complete = complete;
    notifyListeners();
  }

  void Function()? _onChange;

  /// Advance to the next base clip.
  ///
  /// Use this to leave a clip configured with [ComposerClip.loopUntilAdvance].
  void next() {
    _onChange?.call();
  }

  /// Jump directly to the base clip at [index].
  void jumpTo(int index) {
    assert(index >= 0);
    _index = index;
    _complete = false;
    notifyListeners();
    _onChange?.call();
  }

  /// Restart the composition from the first clip.
  void restart() {
    jumpTo(initialIndex);
  }
}

/// One animation in a [Composer] flow.
class ComposerClip {
  const ComposerClip({
    required this.lottie,
    this.loopUntilAdvance = false,
    this.loop = false,
    this.overlap = Duration.zero,
    this.layered = false,
    this.fadeDuration,
  });

  /// Asset-bundle animation.
  ComposerClip.asset(
    String name, {
    AssetBundle? bundle,
    String? package,
    LottieImageProviderFactory? imageProviderFactory,
    LottieDecoder? decoder,
    bool? backgroundLoading,
    this.loopUntilAdvance = false,
    this.loop = false,
    this.overlap = Duration.zero,
    this.layered = false,
    this.fadeDuration,
  }) : lottie = AssetLottie(
         name,
         bundle: bundle,
         package: package,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  /// Network animation.
  ComposerClip.network(
    String src, {
    http.Client? client,
    Map<String, String>? headers,
    LottieImageProviderFactory? imageProviderFactory,
    LottieDecoder? decoder,
    bool? backgroundLoading,
    this.loopUntilAdvance = false,
    this.loop = false,
    this.overlap = Duration.zero,
    this.layered = false,
    this.fadeDuration,
  }) : lottie = NetworkLottie(
         src,
         client: client,
         headers: headers,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  /// File animation.
  ComposerClip.file(
    Object file, {
    LottieImageProviderFactory? imageProviderFactory,
    LottieDecoder? decoder,
    bool? backgroundLoading,
    this.loopUntilAdvance = false,
    this.loop = false,
    this.overlap = Duration.zero,
    this.layered = false,
    this.fadeDuration,
  }) : lottie = FileLottie(
         file,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  /// In-memory animation.
  ComposerClip.memory(
    Uint8List bytes, {
    LottieImageProviderFactory? imageProviderFactory,
    LottieDecoder? decoder,
    bool? backgroundLoading,
    this.loopUntilAdvance = false,
    this.loop = false,
    this.overlap = Duration.zero,
    this.layered = false,
    this.fadeDuration,
  }) : lottie = MemoryLottie(
         bytes,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  /// The animation to load.
  final LottieProvider lottie;

  /// Loop this clip until [ComposerController.next] is called.
  ///
  /// Useful for loading states in onboarding or payment flows.
  final bool loopUntilAdvance;

  /// Loop this clip while it is active.
  final bool loop;

  /// Start this clip before the previous base clip finishes.
  ///
  /// When [layered] is `true`, the clip fades in on top of the current base clip.
  final Duration overlap;

  /// Render on top of the active base clip instead of replacing it.
  ///
  /// Perfect for confetti, badges, or celebratory overlays.
  final bool layered;

  /// Override the composer-wide crossfade duration for this clip.
  final Duration? fadeDuration;
}

/// Composes multiple Lottie clips into one synchronized flow.
///
/// [Composer] automatically handles sequencing, crossfades, and layered
/// overlaps between clips. It is designed for onboarding, checkout, and payment
/// flows where loading, success, and celebration animations should feel like one
/// continuous experience.
///
/// ```dart
/// final composer = ComposerController();
///
/// Composer(
///   controller: composer,
///   children: [
///     ComposerClip.asset(
///       'assets/loading.json',
///       loopUntilAdvance: true,
///     ),
///     ComposerClip.asset('assets/success.json'),
///     ComposerClip.asset(
///       'assets/confetti.json',
///       layered: true,
///       overlap: const Duration(milliseconds: 400),
///     ),
///   ],
///   onComplete: () {
///     // Entire flow finished.
///   },
/// );
///
/// // Later, when the async work completes:
/// composer.next();
/// ```
class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.children,
    this.controller,
    this.fadeDuration = const Duration(milliseconds: 300),
    this.autoPlay = true,
    this.frameRate,
    this.delegates,
    this.theme,
    this.options,
    this.onLoaded,
    this.onClipStart,
    this.onClipComplete,
    this.onComplete,
    this.frameBuilder,
    this.errorBuilder,
    this.width,
    this.height,
    this.fit,
    this.alignment,
    this.addRepaintBoundary,
    this.filterQuality,
    this.onWarning,
    this.renderCache,
  }) : assert(children.length > 0, 'children must not be empty');

  /// Clips to compose, in playback order.
  final List<ComposerClip> children;

  /// Optional imperative controller for advancing the flow.
  final ComposerController? controller;

  /// Default crossfade duration between base clips.
  final Duration fadeDuration;

  /// Whether the first clip should start automatically once loaded.
  final bool autoPlay;

  final FrameRate? frameRate;
  final LottieDelegates? delegates;
  final LottieTheme? theme;
  final LottieOptions? options;
  final void Function(LottieComposition composition, int index)? onLoaded;
  final void Function(int index)? onClipStart;
  final void Function(int index)? onClipComplete;
  final VoidCallback? onComplete;
  final LottieFrameBuilder? frameBuilder;
  final ImageErrorWidgetBuilder? errorBuilder;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final AlignmentGeometry? alignment;
  final bool? addRepaintBoundary;
  final FilterQuality? filterQuality;
  final WarningCallback? onWarning;
  final RenderCache? renderCache;

  @override
  State<Composer> createState() => _ComposerState();
}

class _ClipPlayback {
  _ClipPlayback({required this.controller, required this.opacity});

  final AnimationController controller;
  final AnimationController opacity;
  LottieComposition? composition;
  Timer? overlapTimer;
  bool started = false;
}

class _ComposerState extends State<Composer>
    with TickerProviderStateMixin {
  final Map<int, _ClipPlayback> _playbacks = {};
  final Map<int, LottieComposition> _compositions = {};
  late List<int> _baseIndices;
  late Map<int, List<int>> _layeredByBase;
  int _baseIndex = 0;
  int _generation = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _rebuildClipGroups();
    _baseIndex = widget.controller?.initialIndex ?? 0;
    widget.controller?._bind(_handleControllerSignal);
  }

  @override
  void didUpdateWidget(Composer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._unbind();
      widget.controller?._bind(_handleControllerSignal);
    }
    if (oldWidget.children != widget.children) {
      _disposePlaybacks();
      _compositions.clear();
      _rebuildClipGroups();
      _baseIndex = widget.controller?.index ?? 0;
      _started = false;
      unawaited(_startCurrentBase(initial: true));
    } else if (oldWidget.controller?.index != widget.controller?.index &&
        widget.controller != null) {
      unawaited(_jumpToBase(widget.controller!.index));
    }
  }

  void _rebuildClipGroups() {
    _baseIndices = <int>[];
    _layeredByBase = <int, List<int>>{};
    var lastBase = -1;
    for (var i = 0; i < widget.children.length; i++) {
      final clip = widget.children[i];
      if (clip.layered) {
        if (lastBase == -1) {
          throw FlutterError(
            'ComposerClip at index $i is layered but no base clip precedes it.',
          );
        }
        _layeredByBase.putIfAbsent(lastBase, () => <int>[]).add(i);
      } else {
        _baseIndices.add(i);
        lastBase = i;
      }
    }
    if (_baseIndices.isEmpty) {
      throw FlutterError('Composer requires at least one non-layered clip.');
    }
  }

  void _handleControllerSignal() {
    final requested = widget.controller?.index ?? _baseIndex;
    if (requested != _baseIndex) {
      unawaited(_jumpToBase(requested));
      return;
    }
    unawaited(_advanceFromCurrentBase());
  }

  Future<void> _jumpToBase(int targetBaseIndex) async {
    if (targetBaseIndex < 0 || targetBaseIndex >= _baseIndices.length) {
      return;
    }
    final generation = ++_generation;
    await _fadeOutActiveClips(generation: generation);
    if (!mounted || generation != _generation) {
      return;
    }
    _baseIndex = targetBaseIndex;
    widget.controller?._setIndex(targetBaseIndex);
    await _startCurrentBase(initial: true, generation: generation);
  }

  Future<void> _startCurrentBase({
    bool initial = false,
    int? generation,
  }) async {
    final activeGeneration = generation ?? ++_generation;
    if (!widget.autoPlay && initial && !_started) {
      return;
    }
    _started = true;

    final clipIndex = _baseIndices[_baseIndex];
    await _ensureLottieComposition(clipIndex);
    if (!mounted || activeGeneration != _generation) {
      return;
    }

    await _playClip(
      clipIndex,
      initial: initial,
      generation: activeGeneration,
    );
    _scheduleLayeredClips(clipIndex, generation: activeGeneration);
  }

  void _scheduleLayeredClips(int baseClipIndex, {required int generation}) {
    final layered = _layeredByBase[baseClipIndex];
    if (layered == null) {
      return;
    }

    final basePlayback = _playbacks[baseClipIndex];
    final baseDuration = basePlayback?.composition?.duration;
    if (baseDuration == null) {
      return;
    }

    for (final layeredIndex in layered) {
      final clip = widget.children[layeredIndex];
      final startDelay = _overlapStartDelay(baseDuration, clip.overlap);
      _playbacks[layeredIndex]?.overlapTimer?.cancel();
      final playback = _playbacks.putIfAbsent(
        layeredIndex,
        () => _createPlayback(layeredIndex),
      );
      playback.overlapTimer = Timer(startDelay, () {
        if (!mounted || generation != _generation) {
          return;
        }
        unawaited(_playClip(layeredIndex, generation: generation));
      });
    }
  }

  Duration _overlapStartDelay(Duration baseDuration, Duration overlap) {
    if (overlap <= Duration.zero) {
      return Duration.zero;
    }
    final remaining = baseDuration - overlap;
    if (remaining <= Duration.zero) {
      return Duration.zero;
    }
    return remaining;
  }

  Future<void> _advanceFromCurrentBase() async {
    final generation = ++_generation;
    final currentClipIndex = _baseIndices[_baseIndex];
    final currentClip = widget.children[currentClipIndex];

    if (currentClip.loopUntilAdvance) {
      await _stopClip(currentClipIndex, fadeOut: true, generation: generation);
      if (!mounted || generation != _generation) {
        return;
      }
    } else {
      _playbacks[currentClipIndex]?.controller.stop();
    }

    if (_baseIndex >= _baseIndices.length - 1) {
      await _fadeOutActiveClips(generation: generation);
      if (!mounted || generation != _generation) {
        return;
      }
      widget.controller?._setComplete(true);
      widget.onComplete?.call();
      return;
    }

    final previousBaseIndex = currentClipIndex;
    _baseIndex += 1;
    widget.controller?._setIndex(_baseIndex);
    final nextClipIndex = _baseIndices[_baseIndex];

    await _crossfadeBase(
      fromIndex: previousBaseIndex,
      toIndex: nextClipIndex,
      generation: generation,
    );
  }

  Future<void> _crossfadeBase({
    required int fromIndex,
    required int toIndex,
    required int generation,
  }) async {
    await _ensureLottieComposition(toIndex);
    if (!mounted || generation != _generation) {
      return;
    }

    final fromPlayback = _playbacks[fromIndex];
    final toPlayback = _playbacks.putIfAbsent(
      toIndex,
      () => _createPlayback(toIndex),
    );
    toPlayback.started = true;
    toPlayback.controller.duration = toPlayback.composition?.duration;

    await Future.wait(<Future<void>>[
      toPlayback.opacity.forward(from: toPlayback.opacity.value),
      if (fromPlayback != null && fromPlayback.started)
        _stopClip(fromIndex, fadeOut: true, generation: generation),
    ]);
    if (!mounted || generation != _generation) {
      return;
    }

    widget.onClipStart?.call(toIndex);
    toPlayback.controller.stop();
    toPlayback.controller.value = 0.0;

    final clip = widget.children[toIndex];
    if (clip.loopUntilAdvance || clip.loop) {
      toPlayback.controller.repeat();
      _scheduleLayeredClips(toIndex, generation: generation);
      return;
    }

    _scheduleLayeredClips(toIndex, generation: generation);
    unawaited(_runBaseClipToCompletion(toIndex, generation: generation));
  }

  Future<void> _runBaseClipToCompletion(
    int clipIndex, {
    required int generation,
  }) async {
    final playback = _playbacks[clipIndex];
    if (playback == null) {
      return;
    }

    await playback.controller.forward(from: 0.0);
    if (!mounted || generation != _generation) {
      return;
    }

    widget.onClipComplete?.call(clipIndex);
    if (_baseIndices[_baseIndex] == clipIndex) {
      await _advanceFromCurrentBase();
    }
  }

  Future<void> _ensureLottieComposition(int clipIndex) async {
    if (_compositions.containsKey(clipIndex)) {
      return;
    }
    final composition = await widget.children[clipIndex].lottie.load();
    if (!mounted) {
      return;
    }
    _compositions[clipIndex] = composition;
    final playback =
        _playbacks.putIfAbsent(clipIndex, () => _createPlayback(clipIndex));
    playback.composition = composition;
    playback.controller.duration = composition.duration;
    widget.onLoaded?.call(composition, clipIndex);
  }

  _ClipPlayback _createPlayback(int clipIndex) {
    return _ClipPlayback(
      controller: AnimationController(vsync: this),
      opacity: AnimationController(
        vsync: this,
        duration: _fadeDurationFor(clipIndex),
        lowerBound: 0.0,
        upperBound: 1.0,
        value: 0.0,
      ),
    );
  }

  Duration _fadeDurationFor(int clipIndex) {
    return widget.children[clipIndex].fadeDuration ?? widget.fadeDuration;
  }

  Future<void> _playClip(
    int clipIndex, {
    bool initial = false,
    required int generation,
  }) async {
    await _ensureLottieComposition(clipIndex);
    if (!mounted || generation != _generation) {
      return;
    }

    final clip = widget.children[clipIndex];
    final playback = _playbacks.putIfAbsent(
      clipIndex,
      () => _createPlayback(clipIndex),
    );
    playback.overlapTimer?.cancel();
    playback.started = true;
    playback.controller.duration = playback.composition?.duration;

    if (!initial || playback.opacity.value == 0.0) {
      await playback.opacity.forward(from: playback.opacity.value);
    } else {
      playback.opacity.value = 1.0;
    }

    widget.onClipStart?.call(clipIndex);
    playback.controller.stop();
    playback.controller.value = 0.0;

    if (clip.loopUntilAdvance || clip.loop) {
      playback.controller.repeat();
      return;
    }

    await playback.controller.forward(from: 0.0);
    if (!mounted || generation != _generation) {
      return;
    }

    widget.onClipComplete?.call(clipIndex);
    final isCurrentBase = !clip.layered && _baseIndices[_baseIndex] == clipIndex;
    if (isCurrentBase && !clip.loopUntilAdvance) {
      await _advanceFromCurrentBase();
      return;
    }

    if (clip.layered) {
      await _stopClip(clipIndex, fadeOut: true, generation: generation);
    }
  }

  Future<void> _stopClip(
    int clipIndex, {
    required bool fadeOut,
    required int generation,
  }) async {
    final playback = _playbacks[clipIndex];
    if (playback == null) {
      return;
    }
    playback.overlapTimer?.cancel();
    playback.controller.stop();
    if (fadeOut) {
      await playback.opacity.reverse(from: playback.opacity.value);
    } else {
      playback.opacity.value = 0.0;
    }
    if (!mounted || generation != _generation) {
      return;
    }
    playback.started = false;
  }

  Future<void> _fadeOutActiveClips({
    required int generation,
  }) async {
    final futures = <Future<void>>[];
    for (final entry in _playbacks.entries) {
      final playback = entry.value;
      if (!playback.started) {
        continue;
      }
      futures.add(
        _stopClip(entry.key, fadeOut: true, generation: generation),
      );
    }
    await Future.wait(futures);
  }

  void _disposePlaybacks() {
    for (final playback in _playbacks.values) {
      playback.overlapTimer?.cancel();
      playback.controller.dispose();
      playback.opacity.dispose();
    }
    _playbacks.clear();
  }

  @override
  void dispose() {
    widget.controller?._unbind();
    _disposePlaybacks();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleIndices = <int>[];
    for (final playbackEntry in _playbacks.entries) {
      if (playbackEntry.value.started || playbackEntry.value.opacity.value > 0) {
        visibleIndices.add(playbackEntry.key);
      }
    }

    visibleIndices.sort((a, b) {
      final aLayered = widget.children[a].layered;
      final bLayered = widget.children[b].layered;
      if (aLayered == bLayered) {
        return a.compareTo(b);
      }
      return aLayered ? 1 : -1;
    });

    if (visibleIndices.isEmpty && widget.autoPlay) {
      final firstBase = _baseIndices[_baseIndex];
      visibleIndices.add(firstBase);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _started) {
          return;
        }
        unawaited(_startCurrentBase(initial: true));
      });
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        alignment: widget.alignment ?? Alignment.center,
        fit: StackFit.expand,
        children: [
          for (final index in visibleIndices)
            FadeTransition(
              opacity: _playbacks[index]?.opacity ?? kAlwaysCompleteAnimation,
                child: LottieBuilder(
                lottie: widget.children[index].lottie,
                controller: _playbacks[index]?.controller,
                animate: false,
                frameRate: widget.frameRate,
                delegates: LottieTheme.merge(widget.theme, widget.delegates),
                options: widget.options,
                onLoaded: (composition) {
                  final playback = _playbacks.putIfAbsent(
                    index,
                    () => _createPlayback(index),
                  );
                  if (playback.composition == null) {
                    playback.composition = composition;
                    playback.controller.duration = composition.duration;
                    _compositions[index] = composition;
                    widget.onLoaded?.call(composition, index);
                  }
                },
                frameBuilder: widget.frameBuilder,
                errorBuilder: widget.errorBuilder,
                width: widget.width,
                height: widget.height,
                fit: widget.fit,
                alignment: widget.alignment,
                addRepaintBoundary: widget.addRepaintBoundary,
                filterQuality: widget.filterQuality,
                onWarning: widget.onWarning,
                renderCache: widget.renderCache,
              ),
            ),
        ],
      ),
    );
  }
}

const Animation<double> kAlwaysCompleteAnimation = AlwaysStoppedAnimation(1.0);
