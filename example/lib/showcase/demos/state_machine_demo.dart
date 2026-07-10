import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

enum HeartState { idle, pressed, liked }

class StateMachineDemo extends StatefulWidget {
  const StateMachineDemo({super.key});

  @override
  State<StateMachineDemo> createState() => _StateMachineDemoState();
}

class _StateMachineDemoState extends State<StateMachineDemo> {
  final _controller = LottieStateMachineController<HeartState>(
    HeartState.idle,
  );

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'State Machine',
      subtitle:
          'Map logical app states to Lottie marker segments. Transitions '
          'play automatically when the state changes.',
      footer: Wrap(
        spacing: 8,
        children: [
          FilledButton(
            onPressed: () => _controller.change(HeartState.idle),
            child: const Text('Idle'),
          ),
          FilledButton(
            onPressed: () => _controller.change(HeartState.pressed),
            child: const Text('Pressed'),
          ),
          FilledButton(
            onPressed: () => _controller.change(HeartState.liked),
            child: const Text('Liked'),
          ),
        ],
      ),
      child: DemoCard(
        child: SizedBox(
          height: 180,
          child: LottieStateMachine.asset(
            ShowcaseAssets.heart,
            state: HeartState.idle,
            controller: _controller,
            states: const {
              HeartState.idle: LottieState(
                fromMarker: 'touchUpCancel',
                toMarker: 'touchDownStart',
              ),
              HeartState.pressed: LottieState(
                fromMarker: 'touchDownStart',
                toMarker: 'touchDownEnd',
              ),
              HeartState.liked: LottieState(
                fromMarker: 'touchDownEnd',
                toMarker: 'touchUpEnd',
              ),
            },
            transitions: const [
              LottieStateTransition(
                from: HeartState.pressed,
                to: HeartState.liked,
                fromMarker: 'touchDownEnd',
                toMarker: 'touchUpEnd',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
