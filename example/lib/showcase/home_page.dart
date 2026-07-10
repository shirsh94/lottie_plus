import 'package:flutter/material.dart';

import 'demos/analytics_demo.dart';
import 'demos/animation_builder_demo.dart';
import 'demos/composer_demo.dart';
import 'demos/gesture_demo.dart';
import 'demos/hero_demo.dart';
import 'demos/interactions_demo.dart';
import 'demos/markers_events_demo.dart';
import 'demos/prefetch_cache_demo.dart';
import 'demos/samples_gallery_page.dart';
import 'demos/state_machine_demo.dart';
import 'demos/theme_demo.dart';
import 'demos/timeline_inspector_demo.dart';

class ShowcaseHomePage extends StatelessWidget {
  const ShowcaseHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('lottie_plus'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            'Feature showcase',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Nine focused animations. Every screen demonstrates one '
            'lottie_plus capability.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          _Section(
            title: 'Input & Playback',
            items: [
              _ShowcaseItem(
                icon: Icons.touch_app_outlined,
                title: 'Interactions',
                subtitle: 'Drag, scroll, swipe, pinch',
                builder: (_) => const InteractionsDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.swipe_outlined,
                title: 'Gesture Presets',
                subtitle: 'Pull, wallet, scrub',
                builder: (_) => const GestureDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.flag_outlined,
                title: 'Marker Navigation',
                subtitle: 'playMarker() + events',
                builder: (_) => const MarkersEventsDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.account_tree_outlined,
                title: 'State Machine',
                subtitle: 'App states → markers',
                builder: (_) => const StateMachineDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.playlist_play_outlined,
                title: 'Animation Builder',
                subtitle: 'Declarative .then() chains',
                builder: (_) => const AnimationBuilderDemo(),
              ),
            ],
          ),
          _Section(
            title: 'Composition & Styling',
            items: [
              _ShowcaseItem(
                icon: Icons.layers_outlined,
                title: 'Composer',
                subtitle: 'Sequence + layered clips',
                builder: (_) => const ComposerDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.palette_outlined,
                title: 'Runtime Theme',
                subtitle: 'Light, dark, brand',
                builder: (_) => const ThemeDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.flight_takeoff_outlined,
                title: 'Hero Transitions',
                subtitle: 'Seamless route flights',
                builder: (_) => const HeroDemoHome(),
              ),
            ],
          ),
          _Section(
            title: 'Performance & Production',
            items: [
              _ShowcaseItem(
                icon: Icons.cloud_download_outlined,
                title: 'Prefetch & Smart LottieCache',
                subtitle: 'Network warmup + offline',
                builder: (_) => const PrefetchLottieCacheDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.analytics_outlined,
                title: 'Animation Analytics',
                subtitle: 'Completion & abandonment',
                builder: (_) => const AnalyticsDemo(),
              ),
              _ShowcaseItem(
                icon: Icons.timeline_outlined,
                title: 'Timeline & Inspector',
                subtitle: 'Scrub, markers, FPS',
                builder: (_) => const TimelineInspectorDemo(),
              ),
            ],
          ),
          _Section(
            title: 'Samples',
            items: [
              _ShowcaseItem(
                icon: Icons.grid_view_outlined,
                title: 'All 9 animations',
                subtitle: 'Browse bundled assets',
                builder: (_) => const SamplesGalleryPage(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});

  final String title;
  final List<_ShowcaseItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        for (final item in items) item,
      ],
    );
  }
}

class _ShowcaseItem extends StatelessWidget {
  const _ShowcaseItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.builder,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon, size: 20)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: builder),
          );
        },
      ),
    );
  }
}
