import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class MarkersEventsDemo extends StatefulWidget {
  const MarkersEventsDemo({super.key});

  @override
  State<MarkersEventsDemo> createState() => _MarkersEventsDemoState();
}

class _MarkersEventsDemoState extends State<MarkersEventsDemo> {
  final _markers = MarkerController();
  final _events = <String>[];

  void _log(String message) {
    setState(() => _events.insert(0, message));
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Marker Navigation',
      subtitle:
          'Call playMarker("touchUpEnd") instead of calculating frame numbers. '
          'Events fire when markers are entered or segments finish.',
      footer: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final name in const [
            'touchDownStart',
            'touchDownEnd',
            'touchUpEnd',
          ])
            FilledButton.tonal(
              onPressed: () => _markers.playMarker(name),
              child: Text(name),
            ),
          OutlinedButton(
            onPressed: () => _markers.playBetween(
              'touchDownStart',
              'touchUpEnd',
            ),
            child: const Text('Play full like'),
          ),
        ],
      ),
      child: Column(
        children: [
          DemoCard(
            child: SizedBox(
              height: 160,
              child: Lottie.asset(
                ShowcaseAssets.heart,
                markerController: _markers,
                onMarkerReached: (marker) => _log('Marker reached: $marker'),
                onSegmentFinished: () => _log('Segment finished'),
                onLoopComplete: () => _log('Loop complete'),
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
                EventLog(events: _events),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
