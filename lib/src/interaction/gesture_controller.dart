import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'gesture.dart';

/// Drives animation progress from [LottieGesture] input.
class LottieGestureController {
  LottieGestureController({
    required TickerProvider vsync,
    required LottieGesture gesture,
    Duration duration = const Duration(milliseconds: 300),
  }) : _gesture = gesture,
       _controller = AnimationController(vsync: vsync, duration: duration);

  final LottieGesture _gesture;
  final AnimationController _controller;

  Animation<double> get animation => _controller;

  AnimationController get controller => _controller;

  double get value => _controller.value;

  void updateDuration(Duration duration) {
    _controller.duration = duration;
  }

  void handlePanDown(Offset localPosition, Size size) {
    if (!_gesture.dragToProgress) {
      return;
    }
    _controller.stop();
    _setProgressFromDrag(localPosition, size);
  }

  void handlePanUpdate(Offset localPosition, Size size) {
    if (!_gesture.dragToProgress) {
      return;
    }
    _setProgressFromDrag(localPosition, size);
  }

  Future<void> handlePanEnd(DragEndDetails details, Size size) async {
    if (!_gesture.dragToProgress) {
      return;
    }

    final resolvedAxis = _gesture.resolvedAxis(size);
    final dimension = _primaryDimension(size, resolvedAxis);
    if (dimension <= 0) {
      return;
    }

    final velocity = _primaryVelocity(details.velocity, resolvedAxis) / dimension;

    if (_gesture.fling && velocity.abs() > 0.05) {
      await _fling(velocity);
      await _settle();
      return;
    }

    await _settle();
  }

  Future<void> _fling(double velocity) async {
    final simulation = FrictionSimulation(
      _gesture.flingDeceleration,
      _controller.value,
      velocity,
    );
    await _controller.animateWith(simulation);
  }

  Future<void> _settle() async {
    final current = _controller.value;

    if (_gesture.bounce && (current < 0 || current > 1)) {
      await _controller.animateTo(
        current.clamp(0.0, 1.0),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutBack,
      );
      return;
    }

    if (_gesture.snap) {
      await _controller.animateTo(
        current >= _gesture.snapThreshold ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _setProgressFromDrag(Offset localPosition, Size size) {
    final resolvedAxis = _gesture.resolvedAxis(size);
    final dimension = _primaryDimension(size, resolvedAxis);
    if (dimension <= 0) {
      return;
    }

    final rawProgress = _primaryOffset(localPosition, resolvedAxis) / dimension;
    _controller.value = _applyBounce(rawProgress);
  }

  double _applyBounce(double progress) {
    if (!_gesture.bounce) {
      return progress.clamp(0.0, 1.0);
    }
    if (progress >= 0 && progress <= 1) {
      return progress;
    }
    final resistance = _gesture.bounceResistances.clamp(0.05, 1.0);
    if (progress < 0) {
      return progress * resistance;
    }
    return 1 + (progress - 1) * resistance;
  }

  double _primaryDimension(Size size, GestureAxis axis) {
    return axis == GestureAxis.vertical ? size.height : size.width;
  }

  double _primaryOffset(Offset position, GestureAxis axis) {
    return axis == GestureAxis.vertical ? position.dy : position.dx;
  }

  double _primaryVelocity(Velocity velocity, GestureAxis axis) {
    return axis == GestureAxis.vertical
        ? velocity.pixelsPerSecond.dy
        : velocity.pixelsPerSecond.dx;
  }

  void dispose() {
    _controller.dispose();
  }
}

/// Wraps [child] with the gesture handling configured by [gesture].
class LottieGestureDetector extends StatelessWidget {
  const LottieGestureDetector({
    super.key,
    required this.gesture,
    required this.onPanDown,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.child,
  });

  final LottieGesture gesture;
  final void Function(DragDownDetails details, Size size) onPanDown;
  final void Function(DragUpdateDetails details, Size size) onPanUpdate;
  final void Function(DragEndDetails details, Size size) onPanEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.hasBoundedWidth ? constraints.maxWidth : 0,
          constraints.hasBoundedHeight ? constraints.maxHeight : 0,
        );
        final axis = gesture.resolvedAxis(size);

        if (axis == GestureAxis.vertical) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragDown: (details) => onPanDown(details, size),
            onVerticalDragUpdate: (details) => onPanUpdate(details, size),
            onVerticalDragEnd: (details) => onPanEnd(details, size),
            child: child,
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragDown: (details) => onPanDown(details, size),
          onHorizontalDragUpdate: (details) => onPanUpdate(details, size),
          onHorizontalDragEnd: (details) => onPanEnd(details, size),
          child: child,
        );
      },
    );
  }
}
