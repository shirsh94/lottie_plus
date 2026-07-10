import 'dart:math' as math;

import '../core/composition.dart';
import '../core/model/marker.dart';

/// Normalized marker segment on a Lottie timeline (0.0–1.0).
class LottieMarkerSegment {
  const LottieMarkerSegment(this.start, this.end);

  final double start;
  final double end;

  double get distance => (end - start).abs();
}

/// Resolves marker names into normalized playback segments.
class LottieMarkerPlayback {
  LottieMarkerPlayback._();

  /// Resolves a single marker segment by name.
  static LottieMarkerSegment? segmentForMarker(
    LottieComposition composition,
    String markerName,
  ) {
    final marker = composition.getMarker(markerName);
    if (marker == null) {
      return null;
    }
    return LottieMarkerSegment(marker.start, marker.end);
  }

  /// Resolves a segment between two marker names.
  static LottieMarkerSegment? segmentBetween(
    LottieComposition composition, {
    String? from,
    String? to,
  }) {
    final fromMarker = from == null ? null : composition.getMarker(from);
    final toMarker = to == null ? null : composition.getMarker(to);
    if (fromMarker == null && toMarker == null) {
      return null;
    }
    return LottieMarkerSegment(
      fromMarker?.start ?? 0.0,
      toMarker?.start ?? 1.0,
    );
  }

  /// Returns the marker active at [progress], if any.
  static Marker? markerAt(LottieComposition composition, double progress) {
    for (final marker in composition.markers) {
      if (progress >= marker.start && progress <= marker.end) {
        return marker;
      }
    }
    return null;
  }

  /// Duration proportional to segment distance.
  static Duration segmentDuration(
    LottieComposition composition,
    double distance,
  ) {
    final compositionDuration =
        composition.duration ?? const Duration(milliseconds: 300);
    final totalMilliseconds = math.max(1, compositionDuration.inMilliseconds);
    final milliseconds = (totalMilliseconds * distance).round().clamp(
      1,
      totalMilliseconds,
    );
    return Duration(milliseconds: milliseconds);
  }
}
