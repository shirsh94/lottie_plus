import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'core/composition.dart';

/// One step in a [LottieAnimation] playback script.
class LottieAnimationStep {
  const LottieAnimationStep._({
    this.marker,
    this.reverse = false,
    this.loop = false,
    this.delay = Duration.zero,
    this.playFullLottieComposition = false,
  });

  /// Plays a marker segment from a Lottie composition.
  factory LottieAnimationStep.marker(
    String name, {
    bool loop = false,
    bool reverse = false,
  }) => LottieAnimationStep._(
        marker: name,
        loop: loop,
        reverse: reverse,
      );

  /// Waits before the next step starts.
  factory LottieAnimationStep.wait(Duration duration) => LottieAnimationStep._(
    delay: duration,
    reverse: false,
  );

  /// Plays the full composition forward from the current progress.
  static LottieAnimationStep get forward => const LottieAnimationStep._(playFullLottieComposition: true);

  /// Plays the full composition in reverse.
  static LottieAnimationStep get reverseStep => const LottieAnimationStep._(
    playFullLottieComposition: true,
    reverse: true,
  );

  /// Common marker steps for product flows.
  static LottieAnimationStep get success => LottieAnimationStep.marker('success');
  static LottieAnimationStep get confetti => LottieAnimationStep.marker('confetti');
  static LottieAnimationStep get loading => LottieAnimationStep.marker('loading');
  static LottieAnimationStep get loadingLoop => LottieAnimationStep.marker('loading', loop: true);
  static LottieAnimationStep get scale => LottieAnimationStep.marker('scale');
  static LottieAnimationStep get error => LottieAnimationStep.marker('error');

  final String? marker;
  final bool reverse;
  final bool loop;
  final Duration delay;
  final bool playFullLottieComposition;
}

/// Declarative, chainable playback script for a single Lottie animation.
///
/// ```dart
/// Lottie.asset(
///   'assets/checkout.json',
///   animation: LottieAnimation.begin
///       .then(LottieAnimationStep.loading)
///       .then(LottieAnimationStep.success)
///       .then(LottieAnimationStep.confetti)
///       .then(LottieAnimationStep.scale)
///       .then(LottieAnimationStep.reverse),
/// );
/// ```
class LottieAnimation {
  const LottieAnimation._(this.steps);

  /// Start of a playback script.
  static const begin = LottieAnimation._([]);

  /// Steps to execute in order.
  final List<LottieAnimationStep> steps;

  /// Adds [step] to the end of the script.
  LottieAnimation then(LottieAnimationStep step) {
    return LottieAnimation._([...steps, step]);
  }

  /// Whether the script contains any steps.
  bool get isEmpty => steps.isEmpty;
}

class _LottieSegment {
  const _LottieSegment(this.start, this.end);

  final double start;
  final double end;
}

/// Executes a [LottieAnimation] script on an [AnimationController].
class LottieAnimationRunner {
  LottieAnimationRunner({
    required TickerProvider vsync,
  }) : _controller = AnimationController(vsync: vsync);

  final AnimationController _controller;
  void Function(int index, LottieAnimationStep step)? onStepStart;
  void Function(int index, LottieAnimationStep step)? onStepComplete;
  VoidCallback? onComplete;

  LottieComposition? _composition;
  int _generation = 0;
  LottieAnimation _script = LottieAnimation.begin;

  Animation<double> get animation => _controller;

  AnimationController get controller => _controller;

  Future<void> bind({
    required LottieComposition composition,
    required LottieAnimation script,
  }) async {
    _composition = composition;
    _controller.duration = composition.duration;
    _script = script;
    await restart();
  }

  Future<void> restart() async {
    final generation = ++_generation;
    _controller.stop();
    _controller.value = 0.0;

    if (_script.isEmpty || _composition == null) {
      return;
    }

    for (var i = 0; i < _script.steps.length; i++) {
      if (generation != _generation) {
        return;
      }
      final step = _script.steps[i];
      onStepStart?.call(i, step);

      if (step.delay > Duration.zero) {
        await Future<void>.delayed(step.delay);
        if (generation != _generation) {
          return;
        }
      }

      if (step.loop) {
        await _playLoop(
          step,
          generation: generation,
          isLast: i == _script.steps.length - 1,
        );
        if (generation != _generation) {
          return;
        }
      } else {
        await _playStep(step, generation: generation);
        if (generation != _generation) {
          return;
        }
      }

      onStepComplete?.call(i, step);
    }

    onComplete?.call();
  }

  Future<void> _playLoop(
    LottieAnimationStep step, {
    required int generation,
    required bool isLast,
  }) async {
    if (!isLast) {
      await _playStep(step, generation: generation);
      return;
    }

    final segment = _segmentFor(step);
    final start = step.reverse ? segment.end : segment.start;
    final end = step.reverse ? segment.start : segment.end;
    final min = math.min(start, end);
    final max = math.max(start, end);

    _controller.stop();
    _controller.repeat(
      min: min.clamp(0.0, 1.0),
      max: max.clamp(0.0, 1.0),
      reverse: step.reverse,
      period: _segmentDuration((max - min).abs()),
    );

    // Looping steps run until the script is replaced or the widget disposes.
    while (generation == _generation) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
  }

  Future<void> _playStep(
    LottieAnimationStep step, {
    required int generation,
  }) async {
    final segment =
        step.playFullLottieComposition
            ? _LottieSegment(0.0, 1.0)
            : _segmentFor(step);
    final start = step.reverse ? segment.end : segment.start;
    final end = step.reverse ? segment.start : segment.end;
    final distance = (end - start).abs();

    _controller.stop();
    _controller.value = start.clamp(0.0, 1.0);

    if (distance == 0.0) {
      return;
    }

    await _controller.animateTo(
      end.clamp(0.0, 1.0),
      duration: _segmentDuration(distance),
      curve: Curves.linear,
    );
  }

  _LottieSegment _segmentFor(LottieAnimationStep step) {
    final composition = _composition;
    if (composition == null) {
      return const _LottieSegment(0.0, 1.0);
    }

    if (step.marker != null) {
      final marker = composition.getMarker(step.marker!);
      if (marker != null) {
        return _LottieSegment(marker.start, marker.end);
      }
    }

    return const _LottieSegment(0.0, 1.0);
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

  void dispose() {
    _generation += 1;
    _controller.dispose();
  }
}

/// Hosts a Lottie child and drives it with a [LottieAnimation] script.
class LottieAnimationHost extends StatefulWidget {
  const LottieAnimationHost({
    super.key,
    required this.animation,
    required this.composition,
    required this.builder,
    this.onStepStart,
    this.onStepComplete,
    this.onComplete,
  });

  final LottieAnimation animation;
  final LottieComposition? composition;
  final Widget Function(BuildContext context, Animation<double> animation)
      builder;
  final void Function(int index, LottieAnimationStep step)? onStepStart;
  final void Function(int index, LottieAnimationStep step)? onStepComplete;
  final VoidCallback? onComplete;

  @override
  State<LottieAnimationHost> createState() => _LottieAnimationHostState();
}

class _LottieAnimationHostState extends State<LottieAnimationHost>
    with SingleTickerProviderStateMixin {
  late final LottieAnimationRunner _runner = LottieAnimationRunner(vsync: this);

  @override
  void initState() {
    super.initState();
    _runner.onStepStart = widget.onStepStart;
    _runner.onStepComplete = widget.onStepComplete;
    _runner.onComplete = widget.onComplete;
    _bindScript();
  }

  @override
  void didUpdateWidget(LottieAnimationHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _runner.onStepStart = widget.onStepStart;
    _runner.onStepComplete = widget.onStepComplete;
    _runner.onComplete = widget.onComplete;

    if (oldWidget.animation != widget.animation ||
        oldWidget.composition != widget.composition) {
      _bindScript();
    }
  }

  Future<void> _bindScript() async {
    final composition = widget.composition;
    if (composition == null || widget.animation.isEmpty) {
      return;
    }
    await _runner.bind(composition: composition, script: widget.animation);
  }

  @override
  void dispose() {
    _runner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _runner.animation);
  }
}
