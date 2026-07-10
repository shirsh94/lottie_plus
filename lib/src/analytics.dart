import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Types of production analytics events emitted by Lottie widgets.
enum LottieAnalyticsEventType {
  started,
  completed,
  abandoned,
  markerReached,
  loopComplete,
  segmentFinished,
}

/// A single analytics event for animation engagement tracking.
class LottieAnalyticsEvent {
  LottieAnalyticsEvent({
    required this.animationId,
    required this.type,
    this.marker,
    this.progress,
    this.timestamp,
  });

  final String animationId;
  final LottieAnalyticsEventType type;
  final String? marker;
  final double? progress;
  final DateTime? timestamp;

  Map<String, Object?> toJson() {
    return {
      'animationId': animationId,
      'type': type.name,
      'marker': marker,
      'progress': progress,
      'timestampMillis': (timestamp ?? DateTime.now()).millisecondsSinceEpoch,
    };
  }
}

/// Aggregated engagement metrics for one or more animations.
class LottieAnalyticsMetrics {
  const LottieAnalyticsMetrics({
    this.started = 0,
    this.completed = 0,
    this.abandoned = 0,
    this.markerReached = 0,
    this.loopComplete = 0,
    this.segmentFinished = 0,
  });

  final int started;
  final int completed;
  final int abandoned;
  final int markerReached;
  final int loopComplete;
  final int segmentFinished;

  /// Share of started animations that reached completion.
  double get completionRate => started == 0 ? 0.0 : completed / started;

  /// Share of started animations abandoned before completion.
  double get abandonmentRate => started == 0 ? 0.0 : abandoned / started;

  LottieAnalyticsMetrics copyWith({
    int? started,
    int? completed,
    int? abandoned,
    int? markerReached,
    int? loopComplete,
    int? segmentFinished,
  }) {
    return LottieAnalyticsMetrics(
      started: started ?? this.started,
      completed: completed ?? this.completed,
      abandoned: abandoned ?? this.abandoned,
      markerReached: markerReached ?? this.markerReached,
      loopComplete: loopComplete ?? this.loopComplete,
      segmentFinished: segmentFinished ?? this.segmentFinished,
    );
  }
}

typedef LottieAnalyticsCallback = void Function(LottieAnalyticsEvent event);

/// Tracks animation engagement and exposes completion/abandonment rates.
class LottieAnalytics {
  LottieAnalytics({this.onEvent});

  final LottieAnalyticsCallback? onEvent;
  LottieAnalyticsMetrics _metrics = const LottieAnalyticsMetrics();

  /// Current aggregated metrics.
  LottieAnalyticsMetrics get metrics => _metrics;

  /// Records an analytics [event] and updates [metrics].
  void track(LottieAnalyticsEvent event) {
    _metrics = _applyEvent(_metrics, event.type);
    onEvent?.call(event);
  }

  /// Resets all aggregated metrics.
  void reset() {
    _metrics = const LottieAnalyticsMetrics();
  }

  LottieAnalyticsMetrics _applyEvent(
    LottieAnalyticsMetrics metrics,
    LottieAnalyticsEventType type,
  ) {
    switch (type) {
      case LottieAnalyticsEventType.started:
        return metrics.copyWith(started: metrics.started + 1);
      case LottieAnalyticsEventType.completed:
        return metrics.copyWith(completed: metrics.completed + 1);
      case LottieAnalyticsEventType.abandoned:
        return metrics.copyWith(abandoned: metrics.abandoned + 1);
      case LottieAnalyticsEventType.markerReached:
        return metrics.copyWith(markerReached: metrics.markerReached + 1);
      case LottieAnalyticsEventType.loopComplete:
        return metrics.copyWith(loopComplete: metrics.loopComplete + 1);
      case LottieAnalyticsEventType.segmentFinished:
        return metrics.copyWith(segmentFinished: metrics.segmentFinished + 1);
    }
  }
}

/// Session-scoped analytics reporter shared across an app.
class LottieAnalyticsReporter {
  LottieAnalyticsReporter._();

  static final LottieAnalyticsReporter instance = LottieAnalyticsReporter._();

  final LottieAnalytics analytics = LottieAnalytics();

  /// Convenience helper for wiring into [LottieBuilder.onAnalyticsEvent].
  void handle(LottieAnalyticsEvent event) {
    analytics.track(event);
    if (kDebugMode) {
      debugPrint('LottieAnalytics: ${event.type.name} ${event.animationId}');
    }
  }
}

/// Tracks started, completed, and abandoned events for one animation instance.
class LottieAnalyticsScope extends StatefulWidget {
  const LottieAnalyticsScope({
    super.key,
    required this.animationId,
    required this.child,
    this.onAnalyticsEvent,
  });

  final String animationId;
  final Widget child;
  final LottieAnalyticsCallback? onAnalyticsEvent;

  @override
  State<LottieAnalyticsScope> createState() => _LottieAnalyticsScopeState();
}

class _LottieAnalyticsScopeState extends State<LottieAnalyticsScope> {
  var _completed = false;

  @override
  void initState() {
    super.initState();
    _emit(LottieAnalyticsEventType.started);
  }

  @override
  void dispose() {
    if (!_completed) {
      _emit(LottieAnalyticsEventType.abandoned);
    }
    super.dispose();
  }

  void markCompleted({double? progress}) {
    if (_completed) {
      return;
    }
    _completed = true;
    _emit(LottieAnalyticsEventType.completed, progress: progress);
  }

  void report(
    LottieAnalyticsEventType type, {
    String? marker,
    double? progress,
  }) {
    if (type == LottieAnalyticsEventType.completed) {
      markCompleted(progress: progress);
      return;
    }
    _emit(type, marker: marker, progress: progress);
  }

  void _emit(
    LottieAnalyticsEventType type, {
    String? marker,
    double? progress,
  }) {
    widget.onAnalyticsEvent?.call(
      LottieAnalyticsEvent(
        animationId: widget.animationId,
        type: type,
        marker: marker,
        progress: progress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
