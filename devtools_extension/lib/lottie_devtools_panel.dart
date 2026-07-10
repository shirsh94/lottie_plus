import 'dart:async';

import 'package:flutter/material.dart';

import 'lottie_devtools_service.dart';
import 'models.dart';

class LottieDevToolsPanel extends StatefulWidget {
  const LottieDevToolsPanel({super.key});

  @override
  State<LottieDevToolsPanel> createState() => _LottieDevToolsPanelState();
}

class _LottieDevToolsPanelState extends State<LottieDevToolsPanel> {
  final _service = LottieDevToolsService();
  Timer? _pollTimer;
  LottieDevToolsState? _state;
  String? _error;

  @override
  void initState() {
    super.initState();
    _pollTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      unawaited(_refresh());
    });
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final state = await _service.fetchState();
    if (!mounted) {
      return;
    }
    setState(() {
      _state = state;
      _error = state == null ? 'Connect a debug/profile app using lottie_plus.' : null;
    });
  }

  LottieDevToolsSnapshot? get _selected {
    final state = _state;
    if (state == null || state.instances.isEmpty) {
      return null;
    }
    final selectedId = state.selectedId;
    if (selectedId != null) {
      for (final instance in state.instances) {
        if (instance.id == selectedId) {
          return instance;
        }
      }
    }
    return state.instances.first;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snapshot = _selected;

    return Material(
      color: theme.colorScheme.surface,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Lottie Inspector', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          if (_error != null)
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          if (_state != null) _buildInstanceSelector(_state!),
          if (snapshot != null) ...[
            const SizedBox(height: 16),
            _buildMetricsRow(snapshot),
            const SizedBox(height: 16),
            _buildPlaybackControls(snapshot),
            const SizedBox(height: 16),
            _buildSection('Current Frame', _frameCard(snapshot)),
            _buildSection('Current Marker', _markerCard(snapshot)),
            _buildSection('Timeline', _timelineCard(snapshot)),
            _buildSection('Layer Tree', _layerTreeCard(snapshot)),
            _buildSection('Images', _imagesCard(snapshot)),
            _buildSection('Delegates', _delegatesCard(snapshot)),
          ],
        ],
      ),
    );
  }

  Widget _buildInstanceSelector(LottieDevToolsState state) {
    final instances = state.instances;
    if (instances.isEmpty) {
      return const Text('No active Lottie widgets detected.');
    }

    return DropdownButtonFormField<String>(
      value: state.selectedId ?? instances.first.id,
      decoration: const InputDecoration(
        labelText: 'Active instance',
        border: OutlineInputBorder(),
      ),
      items: [
        for (final instance in instances)
          DropdownMenuItem(
            value: instance.id,
            child: Text(instance.debugLabel ?? instance.id),
          ),
      ],
      onChanged: (id) async {
        if (id == null) {
          return;
        }
        await _service.selectInstance(id);
        await _refresh();
      },
    );
  }

  Widget _buildMetricsRow(LottieDevToolsSnapshot snapshot) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _metricTile('FPS', snapshot.fps.toStringAsFixed(0)),
        _metricTile('Memory', _service.formatBytes(snapshot.memoryBytes)),
        _metricTile('CPU', _service.formatMs(snapshot.cpuMs)),
        _metricTile('GPU', _service.formatMs(snapshot.gpuMs)),
      ],
    );
  }

  Widget _metricTile(String label, String value) {
    return Card(
      child: SizedBox(
        width: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaybackControls(LottieDevToolsSnapshot snapshot) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Playback Speed: ${snapshot.playbackSpeed.toStringAsFixed(2)}x'),
          Slider(
            value: snapshot.playbackSpeed.clamp(0.1, 4.0),
            min: 0.1,
            max: 4.0,
            divisions: 39,
            label: '${snapshot.playbackSpeed.toStringAsFixed(1)}x',
            onChanged: (value) async {
              await _service.setPlaybackSpeed(snapshot.id, value);
              await _refresh();
            },
          ),
          Text('Scrub: ${(snapshot.progress * 100).toStringAsFixed(1)}%'),
          Slider(
            value: snapshot.progress.clamp(0.0, 1.0),
            onChanged: (value) async {
              await _service.scrubTo(snapshot.id, value);
              await _refresh();
            },
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _frameCard(LottieDevToolsSnapshot snapshot) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
        '${snapshot.currentFrame} / ${snapshot.totalFrames} '
        '(${(snapshot.progress * 100).toStringAsFixed(1)}%)',
        ),
      ),
    );
  }

  Widget _markerCard(LottieDevToolsSnapshot snapshot) {
    final markers = snapshot.markers;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Active: ${snapshot.currentMarker ?? 'none'}'),
          if (markers.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final marker in markers)
              Text(
                '${marker.name}: '
                '${(marker.start * 100).toStringAsFixed(0)}% – '
                '${(marker.end * 100).toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ],
        ),
      ),
    );
  }

  Widget _timelineCard(LottieDevToolsSnapshot snapshot) {
    final events = snapshot.timeline.reversed.take(12).toList();
    if (events.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('No timeline events yet.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final event in events)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                'frame ${event.frame} · '
                '${(event.progress * 100).toStringAsFixed(1)}% · '
                '${event.marker ?? 'no marker'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _layerTreeCard(LottieDevToolsSnapshot snapshot) {
    final layers = snapshot.layers;
    if (layers.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('No layers loaded.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final layer in layers)
            Padding(
              padding: EdgeInsets.only(left: 12.0 * layer.depth, bottom: 4),
              child: Text(
                '${layer.hidden ? '[hidden] ' : ''}'
                '${layer.name} (${layer.type})',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _imagesCard(LottieDevToolsSnapshot snapshot) {
    final images = snapshot.images;
    if (images.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('No embedded images.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final image in images)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '${image.fileName} · ${image.width}x${image.height} · '
                '${_service.formatBytes(image.memoryBytes)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _delegatesCard(LottieDevToolsSnapshot snapshot) {
    final delegates = snapshot.delegates;
    if (delegates == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('No delegates attached.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Text delegate: ${delegates.hasTextDelegate}'),
          Text('Text style delegate: ${delegates.hasTextStyleDelegate}'),
          Text('Image delegate: ${delegates.hasImageDelegate}'),
          Text('Value delegates: ${delegates.valueDelegateCount}'),
          if (delegates.valueDelegateSummary.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final summary in delegates.valueDelegateSummary)
              Text(summary, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
        ),
      ),
    );
  }
}
