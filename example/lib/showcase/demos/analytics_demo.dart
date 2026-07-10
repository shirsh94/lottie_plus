import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class AnalyticsDemo extends StatefulWidget {
  const AnalyticsDemo({super.key});

  @override
  State<AnalyticsDemo> createState() => _AnalyticsDemoState();
}

class _AnalyticsDemoState extends State<AnalyticsDemo> {
  final _reporter = LottieAnalyticsReporter.instance;
  final _events = <String>[];

  @override
  void initState() {
    super.initState();
    _reporter.analytics.reset();
  }

  void _handleEvent(LottieAnalyticsEvent event) {
    _reporter.handle(event);
    setState(() {
      _events.insert(0, '${event.type.name} · ${event.animationId}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _reporter.analytics.metrics;
    return DemoPage(
      title: 'Animation Analytics',
      subtitle:
          'Track started, completed, and abandoned animations in production. '
          'Completion and abandonment rates update live.',
      child: Column(
        children: [
          DemoCard(
            child: SizedBox(
              height: 140,
              child: Lottie.asset(
                ShowcaseAssets.wave,
                analyticsId: 'wave_demo',
                onAnalyticsEvent: _handleEvent,
                animate: true,
                repeat: false,
              ),
            ),
          ),
          const SizedBox(height: 16),
          DemoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Metrics', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Text('Started: ${metrics.started}'),
                Text('Completed: ${metrics.completed}'),
                Text('Abandoned: ${metrics.abandoned}'),
                Text(
                  'Completion rate: ${(metrics.completionRate * 100).toStringAsFixed(0)}%',
                ),
                Text(
                  'Abandonment rate: ${(metrics.abandonmentRate * 100).toStringAsFixed(0)}%',
                ),
              ],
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
