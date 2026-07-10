import 'package:flutter/material.dart';

class DemoPage extends StatelessWidget {
  const DemoPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.actions,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(subtitle, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          child,
          if (footer != null) ...[
            const SizedBox(height: 24),
            footer!,
          ],
        ],
      ),
    );
  }
}

class DemoCard extends StatelessWidget {
  const DemoCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class EventLog extends StatelessWidget {
  const EventLog({super.key, required this.events, this.emptyMessage});

  final List<String> events;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (events.isEmpty) {
      return Text(
        emptyMessage ?? 'No events yet.',
        style: theme.textTheme.bodySmall,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final event in events.take(8))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('• $event', style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}
