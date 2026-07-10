import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'core/composition.dart';
import 'core/performance_tracker.dart';

/// Debug overlay with live Lottie rendering metrics.
class LottieInspector extends StatefulWidget {
  const LottieInspector({
    super.key,
    this.enabled = true,
    this.child,
    this.composition,
    this.animation,
    this.alignment = Alignment.topRight,
    this.padding = const EdgeInsets.all(8),
    this.sampleInterval = const Duration(seconds: 1),
    this.showRenderTimes = true,
  });

  /// Whether the overlay and metric collection are active.
  final bool enabled;

  /// Optional child to overlay with inspector metrics.
  final Widget? child;

  /// Loaded Lottie composition to inspect.
  final LottieComposition? composition;

  /// Optional animation used to report current frame and repaint ticks.
  final Animation<double>? animation;

  /// Overlay alignment when [child] is provided.
  final AlignmentGeometry alignment;

  /// Overlay padding when [child] is provided.
  final EdgeInsetsGeometry padding;

  /// How often FPS and repaint counters are sampled.
  final Duration sampleInterval;

  /// Show the slowest tracked layer render costs.
  final bool showRenderTimes;

  @override
  State<LottieInspector> createState() => _LottieInspectorState();
}

class _LottieInspectorState extends State<LottieInspector>
    implements FrameListener {
  Timer? _sampleTimer;
  bool? _previousPerformanceTrackingEnabled;
  int _renderedFrames = 0;
  int _animationTicks = 0;
  int _fps = 0;
  int _repaints = 0;
  double _lastRenderCostMs = 0.0;
  double _averageRenderCostMs = 0.0;
  final _recentRenderCosts = <double>[];

  @override
  void initState() {
    super.initState();
    _attachLottieComposition();
    _attachAnimation();
    _updateTimer();
  }

  @override
  void didUpdateWidget(LottieInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.composition != widget.composition ||
        oldWidget.enabled != widget.enabled) {
      _detachLottieComposition(oldWidget.composition);
      _attachLottieComposition();
    }
    if (oldWidget.animation != widget.animation ||
        oldWidget.enabled != widget.enabled) {
      oldWidget.animation?.removeListener(_handleAnimationTick);
      _attachAnimation();
    }
    if (oldWidget.sampleInterval != widget.sampleInterval ||
        oldWidget.enabled != widget.enabled) {
      _updateTimer();
    }
  }

  void _attachLottieComposition() {
    final composition = widget.composition;
    if (!widget.enabled || composition == null) {
      return;
    }
    _previousPerformanceTrackingEnabled =
        composition.performanceTrackingEnabled;
    composition.performanceTrackingEnabled = true;
    composition.performanceTracker.addFrameListener(this);
  }

  void _detachLottieComposition(LottieComposition? composition) {
    if (composition == null) {
      return;
    }
    composition.performanceTracker.removeFrameListener(this);
    final previous = _previousPerformanceTrackingEnabled;
    if (previous != null) {
      composition.performanceTrackingEnabled = previous;
    }
    _previousPerformanceTrackingEnabled = null;
  }

  void _attachAnimation() {
    if (widget.enabled) {
      widget.animation?.addListener(_handleAnimationTick);
    }
  }

  void _handleAnimationTick() {
    _animationTicks++;
  }

  void _updateTimer() {
    _sampleTimer?.cancel();
    if (!widget.enabled) {
      return;
    }
    _sampleTimer = Timer.periodic(widget.sampleInterval, (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _fps = _renderedFrames;
        _repaints = _animationTicks;
        _renderedFrames = 0;
        _animationTicks = 0;
      });
    });
  }

  @override
  void onFrameRendered(double renderTimeMs) {
    _renderedFrames++;
    _lastRenderCostMs = renderTimeMs;
    _recentRenderCosts.add(renderTimeMs);
    if (_recentRenderCosts.length > 30) {
      _recentRenderCosts.removeAt(0);
    }
    final total = _recentRenderCosts.fold<double>(0.0, (sum, ms) => sum + ms);
    _averageRenderCostMs = total / _recentRenderCosts.length;
    if (mounted) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  int get _currentFrame {
    final composition = widget.composition;
    final progress = widget.animation?.value ?? 0.0;
    if (composition == null) {
      return (progress * 100).round();
    }
    return (composition.startFrame + composition.durationFrames * progress)
        .round();
  }

  int get _layerCount => widget.composition?.layers.length ?? 0;

  int get _imageCount => widget.composition?.images.length ?? 0;

  String get _memoryLabel {
    final composition = widget.composition;
    if (composition == null) {
      return '--';
    }
    var bytes = 0;
    for (final image in composition.images.values) {
      final width = image.width;
      final height = image.height;
      bytes += width * height * 4;
    }

    final canvasBytes =
        composition.bounds.width * composition.bounds.height * 4;
    bytes += math.max(0, canvasBytes);

    if (bytes < 1024) {
      return '${bytes}B';
    }
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)}KB';
    }
    return '${(kb / 1024).toStringAsFixed(1)}MB';
  }

  List<_MetricRow> get _metrics {
    final rows = [
      _MetricRow('FPS', _fps.toString()),
      _MetricRow('Layers', _layerCount == 0 ? '--' : _layerCount.toString()),
      _MetricRow('Images', _imageCount.toString()),
      _MetricRow('Memory', _memoryLabel),
      _MetricRow('Frame', _currentFrame.toString()),
      _MetricRow('Repaints', _repaints.toString()),
      _MetricRow('Render', '${_lastRenderCostMs.toStringAsFixed(2)}ms'),
      _MetricRow('Avg', '${_averageRenderCostMs.toStringAsFixed(2)}ms'),
    ];

    if (widget.showRenderTimes && widget.composition != null) {
      final renderTimes =
          widget.composition!.performanceTracker.getSortedRenderTimes();
      for (final layer in renderTimes.reversed.take(3)) {
        if (layer.first == '__container') {
          continue;
        }
        rows.add(
          _MetricRow(layer.first, '${layer.second.toStringAsFixed(2)}ms'),
        );
      }
    }
    return rows;
  }

  @override
  void dispose() {
    _sampleTimer?.cancel();
    widget.animation?.removeListener(_handleAnimationTick);
    _detachLottieComposition(widget.composition);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (!widget.enabled) {
      return child ?? const SizedBox.shrink();
    }

    final panel = _InspectorPanel(rows: _metrics);
    if (child == null) {
      return panel;
    }

    return Stack(
      children: [
        child,
        Positioned.fill(
          child: Padding(
            padding: widget.padding,
            child: Align(alignment: widget.alignment, child: panel),
          ),
        ),
      ],
    );
  }
}

class _MetricRow {
  const _MetricRow(this.label, this.value);

  final String label;
  final String value;
}

class _InspectorPanel extends StatelessWidget {
  const _InspectorPanel({required this.rows});

  final List<_MetricRow> rows;

  @override
  Widget build(BuildContext context) {
    final textStyle = DefaultTextStyle.of(context).style.copyWith(
      color: const Color(0xFFFFFFFF),
      fontSize: 11,
      height: 1.25,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC111827),
        border: Border.all(color: const Color(0x33FFFFFF)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: DefaultTextStyle(
          style: textStyle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Lottie Inspector'),
              const SizedBox(height: 4),
              for (final row in rows)
                _InspectorMetric(label: row.label, value: row.value),
            ],
          ),
        ),
      ),
    );
  }
}

class _InspectorMetric extends StatelessWidget {
  const _InspectorMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 64, child: Text(label)),
        Text(value, textAlign: TextAlign.right),
      ],
    );
  }
}
