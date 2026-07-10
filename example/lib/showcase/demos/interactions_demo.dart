import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class InteractionsDemo extends StatefulWidget {
  const InteractionsDemo({super.key});

  @override
  State<InteractionsDemo> createState() => _InteractionsDemoState();
}

class _InteractionsDemoState extends State<InteractionsDemo>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Interactions',
      subtitle:
          'Drive animation progress from drag, scroll, swipe, and pinch — '
          'no AnimationController required.',
      child: Column(
        children: [
          TabBar(
            controller: _tabs,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Drag'),
              Tab(text: 'Scroll'),
              Tab(text: 'Swipe'),
              Tab(text: 'Pinch'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: TabBarView(
              controller: _tabs,
              children: [
                _InteractionTile(
                  label: 'Interaction.drag',
                  child: Lottie.asset(
                    ShowcaseAssets.menu,
                    interaction: Interaction.drag,
                    fit: BoxFit.contain,
                  ),
                ),
                _InteractionTile(
                  label: 'Interaction.scroll',
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 120),
                        Lottie.asset(
                          ShowcaseAssets.loading,
                          height: 120,
                          interaction: Interaction.scroll,
                        ),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
                _InteractionTile(
                  label: 'Interaction.swipe',
                  child: Lottie.asset(
                    ShowcaseAssets.menu,
                    interaction: Interaction.swipe,
                    fit: BoxFit.contain,
                  ),
                ),
                _InteractionTile(
                  label: 'Interaction.pinch',
                  child: Lottie.asset(
                    ShowcaseAssets.sticker,
                    interaction: Interaction.pinch,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InteractionTile extends StatelessWidget {
  const _InteractionTile({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DemoCard(
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 12),
          Expanded(child: Center(child: child)),
        ],
      ),
    );
  }
}
