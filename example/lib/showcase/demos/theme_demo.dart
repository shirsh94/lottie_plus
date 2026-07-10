import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

enum _ThemePreset { light, dark, brand }

class ThemeDemo extends StatefulWidget {
  const ThemeDemo({super.key});

  @override
  State<ThemeDemo> createState() => _ThemeDemoState();
}

class _ThemeDemoState extends State<ThemeDemo> {
  _ThemePreset _preset = _ThemePreset.light;

  LottieTheme get _theme {
    switch (_preset) {
      case _ThemePreset.light:
        return LottieTheme.light;
      case _ThemePreset.dark:
        return LottieTheme.dark;
      case _ThemePreset.brand:
        return LottieTheme.brand(primary: const Color(0xFF6C5CE7));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Runtime Theme',
      subtitle:
          'Swap fill, stroke, gradient, and shadow colors at runtime without '
          'manual ValueDelegate lists.',
      footer: SegmentedButton<_ThemePreset>(
        segments: const [
          ButtonSegment(value: _ThemePreset.light, label: Text('Light')),
          ButtonSegment(value: _ThemePreset.dark, label: Text('Dark')),
          ButtonSegment(value: _ThemePreset.brand, label: Text('Brand')),
        ],
        selected: {_preset},
        onSelectionChanged: (selection) {
          setState(() => _preset = selection.first);
        },
      ),
      child: DemoCard(
        child: SizedBox(
          height: 220,
          child: Lottie.asset(
            ShowcaseAssets.gradient,
            theme: _theme,
            animate: true,
            repeat: true,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
