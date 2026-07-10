import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class ComposerDemo extends StatefulWidget {
  const ComposerDemo({super.key});

  @override
  State<ComposerDemo> createState() => _ComposerDemoState();
}

class _ComposerDemoState extends State<ComposerDemo> {
  final _controller = ComposerController();
  final _events = <String>[];

  void _log(String message) {
    setState(() => _events.insert(0, message));
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Composer',
      subtitle:
          'Chain clips with crossfade, overlap, and layered confetti — '
          'ideal for onboarding and checkout flows.',
      actions: [
        IconButton(
          icon: const Icon(Icons.replay),
          onPressed: _controller.restart,
        ),
      ],
      child: Column(
        children: [
          DemoCard(
            child: SizedBox(
              height: 200,
              child: Composer(
                controller: _controller,
                onClipStart: (index) => _log('Clip $index started'),
                onClipComplete: (index) => _log('Clip $index finished'),
                onComplete: () => _log('Composer flow complete'),
                children: [
                  ComposerClip.asset(
                    ShowcaseAssets.loading,
                    loopUntilAdvance: true,
                  ),
                  ComposerClip.asset(ShowcaseAssets.thumbsUp),
                  ComposerClip.asset(
                    ShowcaseAssets.fireworks,
                    layered: true,
                    overlap: const Duration(milliseconds: 500),
                  ),
                ],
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
                EventLog(events: _events, emptyMessage: 'Tap replay to start.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
