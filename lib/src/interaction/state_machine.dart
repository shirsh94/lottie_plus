import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import '../lottie_builder.dart';
import '../core/composition.dart';
import '../../lottie_plus.dart';
import '../../lottie_plus.dart';

/// Controls a [StateMachine] imperatively.
class LottieStateMachineController<T> extends ChangeNotifier {
  LottieStateMachineController([T? initialState]) : _state = initialState;

  T? _state;

  /// The current requested state.
  T? get state => _state;

  /// Request the animation to enter [state].
  void change(T state) {
    if (_state == state) {
      return;
    }
    _state = state;
    notifyListeners();
  }

  void _setInitialState(T state) {
    _state ??= state;
  }
}

/// Describes how one logical state should play.
class LottieState {
  const LottieState({
    this.marker,
    this.fromMarker,
    this.toMarker,
    this.loop = false,
    this.reverse = false,
    this.exitOnComplete = false,
  }) : assert(
         marker == null || (fromMarker == null && toMarker == null),
         'Use either marker or fromMarker/toMarker, not both.',
       );

  /// Marker segment to play for this state.
  ///
  /// If omitted, [StateMachine] tries marker names derived from the state,
  /// for example `LoginState.loading` and `loading`.
  final String? marker;

  /// Start marker for a custom segment.
  final String? fromMarker;

  /// End marker for a custom segment.
  final String? toMarker;

  /// Repeat this state segment until the state changes.
  final bool loop;

  /// Play this state segment backwards.
  final bool reverse;

  /// Hide the animation when the state segment finishes.
  final bool exitOnComplete;
}

/// Describes an animation that should play while changing between two states.
class LottieStateTransition<T> {
  const LottieStateTransition({
    required this.from,
    required this.to,
    this.marker,
    this.fromMarker,
    this.toMarker,
    this.reverse = false,
    this.exitOnComplete = false,
  }) : assert(
         marker == null || (fromMarker == null && toMarker == null),
         'Use either marker or fromMarker/toMarker, not both.',
       );

  /// Previous state.
  final T from;

  /// Next state.
  final T to;

  /// Marker segment to play for this transition.
  final String? marker;

  /// Start marker for a custom transition segment.
  final String? fromMarker;

  /// End marker for a custom transition segment.
  final String? toMarker;

  /// Play this transition backwards.
  final bool reverse;

  /// Hide the animation when the transition finishes.
  final bool exitOnComplete;
}

class _LottieSegment {
  const _LottieSegment(this.start, this.end);

  final double start;
  final double end;
}

/// Plays a Lottie animation from logical app states.
///
/// States and transitions are backed by Lottie markers when available. If a
/// state does not specify a marker, the widget tries the state's enum name and
/// string value before falling back to the full animation.
class LottieStateMachine<T> extends StatefulWidget {
  const LottieStateMachine({
    super.key,
    required this.lottie,
    required this.state,
    this.states = const {},
    this.transitions = const [],
    this.controller,
    this.frameRate,
    this.delegates,
    this.theme,
    this.options,
    this.onLoaded,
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
    this.backgroundLoading,
  });

  LottieStateMachine.asset(
    String name, {
    required this.state,
    this.states = const {},
    this.transitions = const [],
    this.controller,
    this.frameRate,
    this.delegates,
    this.theme,
    this.options,
    LottieImageProviderFactory? imageProviderFactory,
    this.onLoaded,
    super.key,
    AssetBundle? bundle,
    this.frameBuilder,
    this.errorBuilder,
    this.width,
    this.height,
    this.fit,
    this.alignment,
    String? package,
    this.addRepaintBoundary,
    this.filterQuality,
    this.onWarning,
    LottieDecoder? decoder,
    this.renderCache,
    this.backgroundLoading,
  }) : lottie = AssetLottie(
         name,
         bundle: bundle,
         package: package,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  LottieStateMachine.network(
    String src, {
    http.Client? client,
    Map<String, String>? headers,
    required this.state,
    this.states = const {},
    this.transitions = const [],
    this.controller,
    this.frameRate,
    this.delegates,
    this.theme,
    this.options,
    LottieImageProviderFactory? imageProviderFactory,
    this.onLoaded,
    super.key,
    this.frameBuilder,
    this.errorBuilder,
    this.width,
    this.height,
    this.fit,
    this.alignment,
    this.addRepaintBoundary,
    this.filterQuality,
    this.onWarning,
    LottieDecoder? decoder,
    this.renderCache,
    this.backgroundLoading,
  }) : lottie = NetworkLottie(
         src,
         client: client,
         headers: headers,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  LottieStateMachine.file(
    Object file, {
    required this.state,
    this.states = const {},
    this.transitions = const [],
    this.controller,
    this.frameRate,
    this.delegates,
    this.theme,
    this.options,
    LottieImageProviderFactory? imageProviderFactory,
    this.onLoaded,
    super.key,
    this.frameBuilder,
    this.errorBuilder,
    this.width,
    this.height,
    this.fit,
    this.alignment,
    this.addRepaintBoundary,
    this.filterQuality,
    this.onWarning,
    LottieDecoder? decoder,
    this.renderCache,
    this.backgroundLoading,
  }) : lottie = FileLottie(
         file,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  LottieStateMachine.memory(
    Uint8List bytes, {
    required this.state,
    this.states = const {},
    this.transitions = const [],
    this.controller,
    this.frameRate,
    this.delegates,
    this.theme,
    this.options,
    LottieImageProviderFactory? imageProviderFactory,
    this.onLoaded,
    this.errorBuilder,
    super.key,
    this.frameBuilder,
    this.width,
    this.height,
    this.fit,
    this.alignment,
    this.addRepaintBoundary,
    this.filterQuality,
    this.onWarning,
    LottieDecoder? decoder,
    this.renderCache,
    this.backgroundLoading,
  }) : lottie = MemoryLottie(
         bytes,
         imageProviderFactory: imageProviderFactory,
         decoder: decoder,
         backgroundLoading: backgroundLoading,
       );

  /// The animation to load.
  final LottieProvider lottie;

  /// Declarative state to display.
  final T state;

  /// Playback options for each state.
  final Map<T, LottieState> states;

  /// Optional transition segments between states.
  final List<LottieStateTransition<T>> transitions;

  /// Optional imperative controller for `controller.change(nextState)`.
  final LottieStateMachineController<T>? controller;

  final FrameRate? frameRate;
  final LottieDelegates? delegates;
  final LottieTheme? theme;
  final LottieOptions? options;
  final void Function(LottieComposition)? onLoaded;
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
  final bool? backgroundLoading;

  @override
  State<LottieStateMachine<T>> createState() => _LottieStateMachineState<T>();
}

class _LottieStateMachineState<T> extends State<LottieStateMachine<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  LottieComposition? _composition;
  T? _currentState;
  bool _visible = true;
  int _playGeneration = 0;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this);
    _attachController();
    _currentState = _effectiveState;
  }

  @override
  void didUpdateWidget(LottieStateMachine<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChange);
      _attachController();
    }
    if (oldWidget.state != widget.state && widget.controller == null) {
      _changeState(widget.state);
    }
  }

  void _attachController() {
    widget.controller?._setInitialState(widget.state);
    widget.controller?.addListener(_handleControllerChange);
  }

  T get _effectiveState => widget.controller?.state ?? widget.state;

  void _handleControllerChange() {
    _changeState(_effectiveState);
  }

  void _handleLoaded(LottieComposition composition) {
    _composition = composition;
    _animation.duration = composition.duration;
    widget.onLoaded?.call(composition);
    unawaited(_enterState(_effectiveState, initial: true));
  }

  Future<void> _changeState(T nextState) async {
    if (_currentState == nextState) {
      return;
    }

    final previousState = _currentState;
    _currentState = nextState;
    _visible = true;
    final generation = ++_playGeneration;

    final transition = _transitionFor(previousState, nextState);
    if (transition != null) {
      await _playTransition(transition, generation);
      if (!mounted || generation != _playGeneration) {
        return;
      }
    }

    await _enterState(nextState, generation: generation);
  }

  LottieStateTransition<T>? _transitionFor(T? from, T to) {
    if (from == null) {
      return null;
    }

    for (final transition in widget.transitions) {
      if (transition.from == from && transition.to == to) {
        return transition;
      }
    }
    return null;
  }

  Future<void> _playTransition(
    LottieStateTransition<T> transition,
    int generation,
  ) async {
    final segment = _segmentFor(
      marker: transition.marker,
      fromMarker: transition.fromMarker,
      toMarker: transition.toMarker,
    );
    await _playSegment(
      segment,
      reverse: transition.reverse,
      exitOnComplete: transition.exitOnComplete,
      generation: generation,
    );
  }

  Future<void> _enterState(
    T state, {
    bool initial = false,
    int? generation,
  }) async {
    if (_composition == null) {
      return;
    }

    final stateConfig = widget.states[state] ?? const LottieState();
    final segment = _segmentForState(state, stateConfig);
    final activeGeneration = generation ?? ++_playGeneration;

    if (stateConfig.loop) {
      _loopSegment(segment, reverse: stateConfig.reverse);
      return;
    }

    if (initial) {
      final start = stateConfig.reverse ? segment.end : segment.start;
      _animation.value = start;
    }

    await _playSegment(
      segment,
      reverse: stateConfig.reverse,
      exitOnComplete: stateConfig.exitOnComplete,
      generation: activeGeneration,
    );
  }

  _LottieSegment _segmentForState(T state, LottieState stateConfig) {
    final explicitSegment = _segmentFor(
      marker: stateConfig.marker,
      fromMarker: stateConfig.fromMarker,
      toMarker: stateConfig.toMarker,
    );
    if (explicitSegment != null) {
      return explicitSegment;
    }

    for (final markerName in _stateMarkerNames(state)) {
      final marker = _composition?.getMarker(markerName);
      if (marker != null) {
        return _LottieSegment(marker.start, marker.end);
      }
    }

    return const _LottieSegment(0.0, 1.0);
  }

  Iterable<String> _stateMarkerNames(T state) sync* {
    yield state.toString();
    if (state is Enum) {
      yield state.name;
    }
    final text = state.toString();
    final dotIndex = text.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < text.length - 1) {
      yield text.substring(dotIndex + 1);
    }
  }

  _LottieSegment? _segmentFor({
    String? marker,
    String? fromMarker,
    String? toMarker,
  }) {
    if (_composition == null) {
      return null;
    }

    if (marker != null) {
      final found = _composition!.getMarker(marker);
      if (found != null) {
        return _LottieSegment(found.start, found.end);
      }
    }

    final from =
        fromMarker == null ? null : _composition!.getMarker(fromMarker);
    final to = toMarker == null ? null : _composition!.getMarker(toMarker);
    if (from != null || to != null) {
      return _LottieSegment(from?.start ?? 0.0, to?.start ?? 1.0);
    }

    return null;
  }

  Future<void> _playSegment(
    _LottieSegment? segment, {
    required bool reverse,
    required bool exitOnComplete,
    required int generation,
  }) async {
    final resolvedSegment = segment ?? const _LottieSegment(0.0, 1.0);
    final start = reverse ? resolvedSegment.end : resolvedSegment.start;
    final end = reverse ? resolvedSegment.start : resolvedSegment.end;
    final distance = (end - start).abs();

    _animation.stop();
    _animation.value = start.clamp(0.0, 1.0);

    if (distance == 0.0) {
      _handleExit(exitOnComplete, generation);
      return;
    }

    await _animation.animateTo(
      end.clamp(0.0, 1.0),
      duration: _segmentDuration(distance),
      curve: Curves.linear,
    );

    _handleExit(exitOnComplete, generation);
  }

  void _loopSegment(_LottieSegment segment, {required bool reverse}) {
    final start = segment.start.clamp(0.0, 1.0);
    final end = segment.end.clamp(0.0, 1.0);
    final min = math.min(start, end);
    final max = math.max(start, end);
    _animation.stop();
    _animation.repeat(
      min: min,
      max: max,
      reverse: reverse,
      period: _segmentDuration((max - min).abs()),
    );
  }

  Duration _segmentDuration(double distance) {
    final compositionDuration =
        _composition?.duration ?? const Duration(milliseconds: 300);
    final totalMilliseconds = math.max(1, compositionDuration.inMilliseconds);
    final milliseconds = (totalMilliseconds * distance).round().clamp(
      1,
      totalMilliseconds,
    );
    return Duration(milliseconds: milliseconds);
  }

  void _handleExit(bool exitOnComplete, int generation) {
    if (!mounted || generation != _playGeneration || !exitOnComplete) {
      return;
    }
    setState(() {
      _visible = false;
    });
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_handleControllerChange);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) {
      return SizedBox(width: widget.width, height: widget.height);
    }

    return LottieBuilder(
      lottie: widget.lottie,
      controller: _animation,
      frameRate: widget.frameRate,
      animate: false,
      delegates: LottieTheme.merge(widget.theme, widget.delegates),
      options: widget.options,
      onLoaded: _handleLoaded,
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
    );
  }
}
