import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class AnimationBuilderDemo extends StatefulWidget {
  const AnimationBuilderDemo({super.key});

  @override
  State<AnimationBuilderDemo> createState() => _AnimationBuilderDemoState();
}

class _AnimationBuilderDemoState extends State<AnimationBuilderDemo> {
  final _events = <String>[];
  int _run = 0;

  LottieAnimation get _script => LottieAnimation.begin
      .then(LottieAnimationStep.marker('touchDownStart'))
      .then(LottieAnimationStep.marker('touchDownEnd'))
      .then(LottieAnimationStep.marker('touchUpEnd'))
      .then(LottieAnimationStep.reverseStep);

  void _log(String message) {
    setState(() => _events.insert(0, message));
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Animation Builder',
      subtitle:
          'Declarative .then() chains replace imperative controller.forward() '
          'and reverse() calls.',
      actions: [
        IconButton(
          icon: const Icon(Icons.replay),
          onPressed: () => setState(() => _run++),
        ),
      ],
      child: Column(
        children: [
          DemoCard(
            child: SizedBox(
              height: 160,
              child: Lottie.asset(
                ShowcaseAssets.heart,
                key: ValueKey(_run),
                animation: _script,
                onLottieAnimationStepStart: (index, step) {
                  _log('Step $index started (${step.marker ?? 'action'})');
                },
                onLottieAnimationStepComplete: (index, step) {
                  _log('Step $index finished');
                },
                onAnimationComplete: () => _log('Script complete'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          DemoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Event log', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                EventLog(events: _events, emptyMessage: 'Tap replay to run.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
