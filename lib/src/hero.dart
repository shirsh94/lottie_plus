import 'package:flutter/widgets.dart';

import 'core/composition.dart';
import 'core/raw_lottie.dart';

/// Wraps a Lottie widget in a [Hero] with frame-continuous flight animation.
///
/// Pass the same [tag] on both routes and keep [progress] in sync (typically
/// via a shared [AnimationController]) for seamless page transitions.
class LottieHero extends StatelessWidget {
  const LottieHero({
    super.key,
    required this.tag,
    required this.child,
    this.composition,
    this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.placeholder,
  });

  /// Hero tag shared between source and destination routes.
  final Object tag;

  /// Lottie widget displayed on this route.
  final Widget child;

  /// Loaded composition used during the hero flight.
  ///
  /// When omitted, the flight shuttle renders [placeholder] or [child].
  final LottieComposition? composition;

  /// Progress animation shared between routes for continuity during flight.
  final Animation<double>? progress;

  /// Optional width for the flight shuttle.
  final double? width;

  /// Optional height for the flight shuttle.
  final double? height;

  /// How the animation fits during the hero flight.
  final BoxFit fit;

  /// Widget shown during flight when [composition] is unavailable.
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: (
        flightContext,
        animation,
        flightDirection,
        fromHeroContext,
        toHeroContext,
      ) {
        final composition = this.composition;
        if (composition == null) {
          return placeholder ?? child;
        }

        return AnimatedBuilder(
          animation: Listenable.merge([
            animation,
            if (progress != null) progress!,
          ]),
          builder: (context, _) {
            final flightProgress = progress?.value ?? animation.value;
            return SizedBox(
              width: width,
              height: height,
              child: RawLottie(
                composition: composition,
                progress: flightProgress.clamp(0.0, 1.0),
                fit: fit,
              ),
            );
          },
        );
      },
      child: child,
    );
  }
}

/// Convenience wrapper for pushing a route with a matching [Hero].
class LottieHeroRoute<T> extends PageRouteBuilder<T> {
  LottieHeroRoute({
    required Widget page,
    RouteSettings? settings,
  }) : super(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) {
            return FadeTransition(
              opacity: animation,
              child: page,
            );
          },
        );
}
