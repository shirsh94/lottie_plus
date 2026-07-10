import 'package:flutter/painting.dart';
import 'delegates.dart';
import '../core/value/drop_shadow.dart';
import 'value_delegate.dart';

/// Runtime color system for Lottie animations.
///
/// Themes automatically generate [LottieDelegates] that recolor fills, strokes,
/// gradients, and drop shadows without hand-written [ValueDelegate] lists.
///
/// ```dart
/// Lottie.asset(
///   'assets/onboarding.json',
///   theme: LottieTheme.dark,
/// );
/// ```
///
/// White-label apps can subclass or use [LottieTheme.brand]:
///
/// ```dart
/// class MyBrandLottieTheme extends LottieTheme {
///   const MyBrandLottieTheme()
///       : super(
///           fill: Color(0xFF0052CC),
///           stroke: Color(0xFF003884),
///           shadowColor: Color(0x660052CC),
///         );
/// }
/// ```
class LottieTheme {
  const LottieTheme({
    this.fill,
    this.stroke,
    this.gradient,
    this.shadow,
    this.shadowColor,
    this.transformColor,
    this.applyFills = true,
    this.applyStrokes = true,
    this.applyGradients = true,
    this.applyShadows = true,
  });

  /// Replaces all solid fill colors.
  final Color? fill;

  /// Replaces all stroke colors.
  final Color? stroke;

  /// Replaces all gradient color stops with this palette.
  final List<Color>? gradient;

  /// Replaces all drop shadows with this value.
  final DropShadow? shadow;

  /// Replaces only the color of existing drop shadows.
  final Color? shadowColor;

  /// Transforms every color-based property using the original animation value.
  ///
  /// When set, this takes precedence over [fill], [stroke], and [gradient].
  final Color Function(Color original)? transformColor;

  /// Whether fill colors should be themed.
  final bool applyFills;

  /// Whether stroke colors should be themed.
  final bool applyStrokes;

  /// Whether gradient colors should be themed.
  final bool applyGradients;

  /// Whether drop shadows should be themed.
  final bool applyShadows;

  /// A theme that leaves the animation colors unchanged.
  static const LottieTheme light = LottieTheme();

  /// A theme suited for dark surfaces.
  static final LottieTheme dark = LottieTheme(
    transformColor: _darkTransform,
    shadowColor: const Color(0x66000000),
    applyShadows: true,
  );

  /// Creates a brand palette for white-label apps.
  factory LottieTheme.brand({
    required Color primary,
    Color? secondary,
    Color? stroke,
    Color? shadowColor,
    List<Color>? gradient,
    Color Function(Color original)? transformColor,
  }) {
    return LottieTheme(
      fill: primary,
      stroke: stroke ?? _darken(primary, 0.15),
      gradient: gradient ?? [primary, secondary ?? _lighten(primary, 0.2)],
      shadowColor: shadowColor ?? primary.withValues(alpha: 0.35),
      transformColor: transformColor,
    );
  }

  /// Builds the delegates needed to apply this theme.
  LottieDelegates toDelegates() {
    final values = buildValueDelegates();
    if (values.isEmpty) {
      return const LottieDelegates();
    }
    return LottieDelegates(values: values);
  }

  /// Builds runtime [ValueDelegate]s for this theme.
  List<ValueDelegate<Object?>> buildValueDelegates() {
    final values = <ValueDelegate<Object?>>[];
    final transform = transformColor;

    if (transform != null) {
      if (applyFills) {
        values.add(
          ValueDelegate.color(
            const ['**'],
            callback: (frame) => transform(frame.value),
          ),
        );
      }
      if (applyStrokes) {
        values.add(
          ValueDelegate.strokeColor(
            const ['**'],
            callback: (frame) => transform(frame.value),
          ),
        );
      }
      if (applyGradients) {
        values.add(
          ValueDelegate.gradientColor(
            const ['**'],
            callback: (frame) => frame.value.map(transform).toList(),
          ),
        );
      }
      if (applyShadows) {
        values.add(
          ValueDelegate.dropShadow(
            const ['**'],
            callback: (frame) {
              return frame.value.copyWith(color: transform(frame.value.color));
            },
          ),
        );
      }
      return values;
    }

    if (applyFills && fill != null) {
      values.add(ValueDelegate.color(const ['**'], value: fill));
    }
    if (applyStrokes && stroke != null) {
      values.add(ValueDelegate.strokeColor(const ['**'], value: stroke));
    }
    if (applyGradients && gradient != null && gradient!.isNotEmpty) {
      values.add(ValueDelegate.gradientColor(const ['**'], value: gradient));
    }
    if (applyShadows) {
      if (shadow != null) {
        values.add(ValueDelegate.dropShadow(const ['**'], value: shadow));
      } else if (shadowColor != null) {
        values.add(
          ValueDelegate.dropShadow(
            const ['**'],
            callback: (frame) => frame.value.copyWith(color: shadowColor),
          ),
        );
      }
    }

    return values;
  }

  /// Combines this theme with existing [delegates].
  ///
  /// Theme values are applied first. Explicit [delegates] win on conflicts.
  LottieDelegates mergeDelegates(LottieDelegates? delegates) {
    final themed = buildValueDelegates();
    if (themed.isEmpty && delegates == null) {
      return const LottieDelegates();
    }
    if (themed.isEmpty) {
      return delegates!;
    }
    if (delegates == null) {
      return LottieDelegates(values: themed);
    }

    return LottieDelegates(
      text: delegates.text,
      textStyle: delegates.textStyle,
      image: delegates.image,
      values: [...themed, ...?delegates.values],
    );
  }

  /// Returns [delegates] with [theme] applied when present.
  static LottieDelegates? merge(LottieTheme? theme, LottieDelegates? delegates) {
    if (theme == null) {
      return delegates;
    }
    return theme.mergeDelegates(delegates);
  }

  static Color _darkTransform(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((1.0 - hsl.lightness).clamp(0.0, 1.0))
        .withSaturation((hsl.saturation * 0.85).clamp(0.0, 1.0))
        .toColor();
  }

  static Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  static Color _lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}
