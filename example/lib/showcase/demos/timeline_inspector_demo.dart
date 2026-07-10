import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class TimelineInspectorDemo extends StatefulWidget {
  const TimelineInspectorDemo({super.key});

  @override
  State<TimelineInspectorDemo> createState() => _TimelineInspectorDemoState();
}

class _TimelineInspectorDemoState extends State<TimelineInspectorDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  LottieComposition? _composition;
  var _showInspector = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Timeline & Inspector',
      subtitle:
          'Scrub markers, preview frames, and overlay FPS metrics during '
          'development.',
      actions: [
        IconButton(
          icon: Icon(_showInspector ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _showInspector = !_showInspector),
        ),
      ],
      child: Column(
        children: [
          if (_showInspector)
            DemoCard(
              child: LottieInspector(
                child: SizedBox(
                  height: 140,
                  child: Lottie.asset(
                    ShowcaseAssets.heart,
                    controller: _controller,
                    onLoaded: (composition) {
                      _composition = composition;
                      _controller
                        ..duration = composition.duration
                        ..repeat();
                    },
                  ),
                ),
              ),
            )
          else
            DemoCard(
              child: SizedBox(
                height: 140,
                child: Lottie.asset(
                  ShowcaseAssets.heart,
                  controller: _controller,
                  onLoaded: (composition) {
                    _composition = composition;
                    _controller
                      ..duration = composition.duration
                      ..repeat();
                  },
                ),
              ),
            ),
          const SizedBox(height: 16),
          DemoCard(
            child: LottieTimeline(
              animation: _controller,
              composition: _composition,
              height: 140,
            ),
          ),
        ],
      ),
    );
  }
}
