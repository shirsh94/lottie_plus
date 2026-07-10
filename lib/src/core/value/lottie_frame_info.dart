/// Data class for use with {@link LottieValueCallback}.
class LottieFrameInfo<T> {
  final double startFrame;
  final double? endFrame;
  final T? startValue;
  final T? endValue;
  final double linearKeyframeProgress;
  final double interpolatedKeyframeProgress;
  final double overallProgress;

  LottieFrameInfo(
    this.startFrame,
    this.endFrame,
    this.startValue,
    this.endValue,
    this.linearKeyframeProgress,
    this.interpolatedKeyframeProgress,
    this.overallProgress,
  );

  /// Returns the current interpolated value based on the overall progress.
  T get value {
    if (startValue == null) return endValue as T;
    if (endValue == null) return startValue as T;
    if (startValue == endValue) return startValue as T;
    
    // For simple types, return the interpolated value
    // This is a simplified version - in a real implementation,
    // you'd need proper interpolation logic based on the type T
    return overallProgress < 0.5 ? startValue as T : endValue as T;
  }
}
