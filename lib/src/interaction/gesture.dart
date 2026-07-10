import 'package:flutter/widgets.dart';

/// Axis used when mapping drag distance to animation progress.
enum GestureAxis {
  /// Pick vertical drag when the widget is taller than it is wide.
  auto,

  /// Map horizontal drag distance to progress.
  horizontal,

  /// Map vertical drag distance to progress.
  vertical,
}

/// Built-in gesture controller for product-style Lottie interactions.
///
/// Replaces manual [GestureDetector], [AnimationController], and progress math
/// for common patterns seen in Instagram, ChatGPT, and Apple Wallet.
///
/// ```dart
/// Lottie.asset(
///   'assets/like.json',
///   gesture: LottieGesture(
///     dragToProgress: true,
///     fling: true,
///     bounce: true,
///   ),
/// );
/// ```
class LottieGesture {
  const LottieGesture({
    this.dragToProgress = true,
    this.fling = true,
    this.bounce = true,
    this.snap = false,
    this.axis = GestureAxis.auto,
    this.flingDeceleration = 0.003,
    this.bounceResistances = 0.35,
    this.snapThreshold = 0.5,
  });

  /// Maps drag distance directly to animation progress.
  final bool dragToProgress;

  /// Continues motion with decay when the user releases a drag.
  final bool fling;

  /// Applies rubber-band resistance outside the 0-1 range.
  final bool bounce;

  /// Snaps to the nearest end when the drag ends without enough velocity.
  final bool snap;

  /// Drag axis used to calculate progress.
  final GestureAxis axis;

  /// Friction coefficient used by fling simulations.
  final double flingDeceleration;

  /// Resistance applied when dragging past the start or end.
  final double bounceResistances;

  /// Progress threshold used by [snap].
  final double snapThreshold;

  /// Balanced defaults for most interactive animations.
  static const standard = LottieGesture();

  /// Vertical pull interactions similar to ChatGPT expand/pull surfaces.
  static const pull = LottieGesture(
    axis: GestureAxis.vertical,
    dragToProgress: true,
    fling: true,
    bounce: true,
  );

  /// Horizontal card-stack interactions similar to Apple Wallet.
  static const wallet = LottieGesture(
    axis: GestureAxis.horizontal,
    dragToProgress: true,
    fling: true,
    bounce: true,
    snap: true,
  );

  /// Scrubbable reel/like interactions similar to Instagram.
  static const scrub = LottieGesture(
    dragToProgress: true,
    fling: true,
    bounce: false,
    snap: false,
  );

  GestureAxis resolvedAxis(Size size) {
    return switch (axis) {
      GestureAxis.horizontal => GestureAxis.horizontal,
      GestureAxis.vertical => GestureAxis.vertical,
      GestureAxis.auto =>
        size.height > size.width && size.height > 0
            ? GestureAxis.vertical
            : GestureAxis.horizontal,
    };
  }
}
