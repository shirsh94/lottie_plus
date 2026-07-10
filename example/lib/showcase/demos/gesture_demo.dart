import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class GestureDemo extends StatefulWidget {
  const GestureDemo({super.key});

  @override
  State<GestureDemo> createState() => _GestureDemoState();
}

class _GestureDemoState extends State<GestureDemo> {
  LottieGesture _gesture = LottieGesture.standard;

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Gesture Presets',
      subtitle:
          'Product-style drag, fling, bounce, and snap physics with zero '
          'controller boilerplate.',
      footer: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Standard'),
            selected: _gesture == LottieGesture.standard,
            onSelected: (_) => setState(() => _gesture = LottieGesture.standard),
          ),
          ChoiceChip(
            label: const Text('Pull'),
            selected: _gesture == LottieGesture.pull,
            onSelected: (_) => setState(() => _gesture = LottieGesture.pull),
          ),
          ChoiceChip(
            label: const Text('Wallet'),
            selected: _gesture == LottieGesture.wallet,
            onSelected: (_) => setState(() => _gesture = LottieGesture.wallet),
          ),
          ChoiceChip(
            label: const Text('Scrub'),
            selected: _gesture == LottieGesture.scrub,
            onSelected: (_) => setState(() => _gesture = LottieGesture.scrub),
          ),
        ],
      ),
      child: DemoCard(
        child: SizedBox(
          height: 260,
          child: Lottie.asset(
            ShowcaseAssets.thumbsUp,
            gesture: _gesture,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
