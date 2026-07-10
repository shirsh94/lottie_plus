import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/composition.dart';
import 'marker_playback.dart';

/// Imperative marker navigation for Lottie animations.
///
/// Attach via [LottieMarkerHost] or call [bind] after the composition loads,
/// then use [playMarker] instead of calculating frame numbers manually.
class MarkerController extends ChangeNotifier {
  AnimationController? _controller;
  LottieComposition? _composition;
  int _playGeneration = 0;
  String? _activeSegmentMarker;

  void Function(String markerName)? onMarkerReached;
  VoidCallback? onLoopComplete;
  VoidCallback? onSegmentFinished;

  /// Bound animation controller, if any.
  AnimationController? get controller => _controller;

  /// Bound composition, if any.
  LottieComposition? get composition => _composition;

  /// Whether this controller is ready to play markers.
  bool get isReady => _controller != null && _composition != null;

  /// Binds an [AnimationController] and loaded [composition].
  void bind({
    required AnimationController controller,
    required LottieComposition composition,
    void Function(String markerName)? onMarkerReached,
    VoidCallback? onLoopComplete,
    VoidCallback? onSegmentFinished,
  }) {
    unbind();
    _controller = controller;
    _composition = composition;
    controller.duration = composition.duration ?? controller.duration;
    this.onMarkerReached = onMarkerReached;
    this.onLoopComplete = onLoopComplete;
    this.onSegmentFinished = onSegmentFinished;
    notifyListeners();
  }

  /// Detaches from the current controller and composition.
  void unbind() {
    _controller = null;
    _composition = null;
    _activeSegmentMarker = null;
    _playGeneration += 1;
  }

  /// Jumps to the start of [markerName] without playing.
  void jumpToMarker(String markerName) {
    final composition = _composition;
    if (composition == null) {
      return;
    }
    final segment = LottieMarkerPlayback.segmentForMarker(
      composition,
      markerName,
    );
    if (segment == null) {
      return;
    }
    _controller?.value = segment.start.clamp(0.0, 1.0);
    _activeSegmentMarker = markerName;
    notifyListeners();
  }

  /// Plays the segment defined by [markerName].
  Future<void> playMarker(
    String markerName, {
    bool loop = false,
    bool reverse = false,
  }) async {
    final composition = _composition;
    final controller = _controller;
    if (composition == null || controller == null) {
      return;
    }

    final segment = LottieMarkerPlayback.segmentForMarker(
      composition,
      markerName,
    );
    if (segment == null) {
      return;
    }

    _activeSegmentMarker = markerName;
    if (loop) {
      _loopSegment(segment, reverse: reverse);
      return;
    }

    await _playSegment(
      segment,
      reverse: reverse,
      onFinished: onSegmentFinished,
    );
  }

  /// Plays between two markers by name.
  Future<void> playBetween(
    String from,
    String to, {
    bool loop = false,
    bool reverse = false,
  }) async {
    final composition = _composition;
    if (composition == null || _controller == null) {
      return;
    }

    final segment = LottieMarkerPlayback.segmentBetween(
      composition,
      from: from,
      to: to,
    );
    if (segment == null) {
      return;
    }

    _activeSegmentMarker = from;
    if (loop) {
      _loopSegment(segment, reverse: reverse);
      return;
    }

    await _playSegment(
      segment,
      reverse: reverse,
      onFinished: onSegmentFinished,
    );
  }

  /// Stops the current marker playback.
  void stop() {
    _playGeneration += 1;
    _controller?.stop();
  }

  Future<void> _playSegment(
    LottieMarkerSegment segment, {
    required bool reverse,
    VoidCallback? onFinished,
  }) async {
    final controller = _controller;
    final composition = _composition;
    if (controller == null || composition == null) {
      return;
    }

    final generation = ++_playGeneration;
    final start = reverse ? segment.end : segment.start;
    final end = reverse ? segment.start : segment.end;
    final distance = (end - start).abs();

    controller.stop();
    controller.value = start.clamp(0.0, 1.0);

    if (distance == 0.0) {
      onFinished?.call();
      return;
    }

    await controller.animateTo(
      end.clamp(0.0, 1.0),
      duration: LottieMarkerPlayback.segmentDuration(composition, distance),
      curve: Curves.linear,
    );

    if (generation == _playGeneration) {
      onFinished?.call();
    }
  }

  void _loopSegment(LottieMarkerSegment segment, {required bool reverse}) {
    final controller = _controller;
    final composition = _composition;
    if (controller == null || composition == null) {
      return;
    }

    final start = segment.start.clamp(0.0, 1.0);
    final end = segment.end.clamp(0.0, 1.0);
    final min = math.min(start, end);
    final max = math.max(start, end);

    controller.stop();
    controller.repeat(
      min: min,
      max: max,
      reverse: reverse,
      period: LottieMarkerPlayback.segmentDuration(
        composition,
        (max - min).abs(),
      ),
    );
  }
}

/// Hosts a Lottie child and binds a [MarkerController] when loaded.
class LottieMarkerHost extends StatefulWidget {
  const LottieMarkerHost({
    super.key,
    required this.composition,
    required this.builder,
    this.markerController,
    this.onMarkerReached,
    this.onLoopComplete,
    this.onSegmentFinished,
  });

  final LottieComposition? composition;
  final MarkerController? markerController;
  final Widget Function(BuildContext context, Animation<double> animation)
  builder;
  final void Function(String markerName)? onMarkerReached;
  final VoidCallback? onLoopComplete;
  final VoidCallback? onSegmentFinished;

  @override
  State<LottieMarkerHost> createState() => _LottieMarkerHostState();
}

class _LottieMarkerHostState extends State<LottieMarkerHost>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String? _lastMarker;
  double _lastProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addListener(_trackProgressEvents);
    _controller.addStatusListener(_trackStatusEvents);
    _bindController();
  }

  @override
  void didUpdateWidget(LottieMarkerHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.composition != widget.composition ||
        oldWidget.markerController != widget.markerController) {
      _bindController();
    }
  }

  void _bindController() {
    final composition = widget.composition;
    final markerController = widget.markerController;
    if (composition == null) {
      return;
    }

    _controller.duration = composition.duration ?? _controller.duration;
    markerController?.bind(
      controller: _controller,
      composition: composition,
      onMarkerReached: widget.onMarkerReached,
      onLoopComplete: widget.onLoopComplete,
      onSegmentFinished: widget.onSegmentFinished,
    );
  }

  void _trackProgressEvents() {
    final composition = widget.composition;
    if (composition == null) {
      return;
    }

    final progress = _controller.value;
    if (_lastProgress > 0.9 && progress < 0.1) {
      widget.onLoopComplete?.call();
      widget.markerController?.onLoopComplete?.call();
    }
    _lastProgress = progress;

    final marker = LottieMarkerPlayback.markerAt(composition, progress);
    final markerName = marker?.name;
    if (markerName != null && markerName != _lastMarker) {
      _lastMarker = markerName;
      widget.onMarkerReached?.call(markerName);
      widget.markerController?.onMarkerReached?.call(markerName);
    } else if (markerName == null) {
      _lastMarker = null;
    }
  }

  void _trackStatusEvents(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    widget.onLoopComplete?.call();
    widget.markerController?.onLoopComplete?.call();
  }

  @override
  void dispose() {
    widget.markerController?.unbind();
    _controller
      ..removeListener(_trackProgressEvents)
      ..removeStatusListener(_trackStatusEvents)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _controller);
  }
}
