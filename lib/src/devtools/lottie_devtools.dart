import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/composition.dart';
import '../theme/delegates.dart';
import '../core/model/layer/layer.dart';
import 'lottie_devtools_snapshot.dart';

typedef LottieDevToolsProgressCallback = void Function(double progress);
typedef LottieDevToolsSpeedCallback = void Function(double speed);

/// Runtime handle for one Lottie instance tracked by DevTools.
class LottieDevToolsHandle {
  LottieDevToolsHandle({
    required this.id,
    this.debugLabel,
  });

  final String id;
  String? debugLabel;
  LottieComposition? composition;
  LottieDelegates? delegates;
  double progress = 0.0;
  double playbackSpeed = 1.0;
  LottieDevToolsProgressCallback? onScrub;
  LottieDevToolsSpeedCallback? onPlaybackSpeedChanged;

  final _timeline = <LottieDevToolsTimelineEvent>[];
  final _frameTimes = <int>[];
  double _lastCpuMs = 0;
  double _lastGpuMs = 0;
  int _lastSampleMillis = 0;
  double _fps = 0;

  void reportFrame({required double renderMs, required bool usedGpuCache}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _lastCpuMs = renderMs;
    _lastGpuMs = usedGpuCache ? renderMs * 0.35 : renderMs * 0.85;
    _frameTimes.add(now);
    _frameTimes.removeWhere((time) => now - time > 1000);
    _fps = _frameTimes.length.toDouble();

    if (_lastSampleMillis == 0 || now - _lastSampleMillis > 120) {
      _lastSampleMillis = now;
      _recordTimeline(now);
    }
  }

  void _recordTimeline(int timestampMillis) {
    final composition = this.composition;
    if (composition == null) {
      return;
    }

    final frame = _currentFrame(composition, progress);
    final marker = _currentMarker(composition, progress);
    final event = LottieDevToolsTimelineEvent(
      timestampMillis: timestampMillis,
      frame: frame,
      marker: marker,
      progress: progress,
    );

    if (_timeline.isNotEmpty) {
      final last = _timeline.last;
      if (last.frame == event.frame &&
          last.marker == event.marker &&
          (last.progress - event.progress).abs() < 0.001) {
        return;
      }
    }

    _timeline.add(event);
    if (_timeline.length > 120) {
      _timeline.removeAt(0);
    }
  }

  LottieDevToolsSnapshot toSnapshot() {
    final composition = this.composition;
    return LottieDevToolsSnapshot(
      id: id,
      debugLabel: debugLabel,
      progress: progress,
      currentFrame:
          composition == null ? 0 : _currentFrame(composition, progress),
      totalFrames: composition?.durationFrames.round() ?? 0,
      currentMarker:
          composition == null ? null : _currentMarker(composition, progress),
      markers: _markersFor(composition),
      layers: _layersFor(composition),
      images: _imagesFor(composition),
      fps: _fps,
      memoryBytes: _memoryBytesFor(composition),
      cpuMs: _lastCpuMs,
      gpuMs: _lastGpuMs,
      delegates: _delegatesFor(delegates),
      playbackSpeed: playbackSpeed,
      timeline: List<LottieDevToolsTimelineEvent>.from(_timeline),
    );
  }

  void scrubTo(double value) {
    progress = value.clamp(0.0, 1.0);
    onScrub?.call(progress);
    _recordTimeline(DateTime.now().millisecondsSinceEpoch);
  }

  void setPlaybackSpeed(double speed) {
    playbackSpeed = speed.clamp(0.1, 4.0);
    onPlaybackSpeedChanged?.call(playbackSpeed);
  }
}

/// Collects runtime Lottie state and exposes VM service extensions for DevTools.
class LottieDevToolsRegistry {
  LottieDevToolsRegistry._();

  static final LottieDevToolsRegistry instance = LottieDevToolsRegistry._();

  final Map<String, LottieDevToolsHandle> _handles = {};
  String? _selectedId;
  var _extensionsRegistered = false;

  void ensureInitialized() {
    if (!kDebugMode && !kProfileMode) {
      return;
    }
    if (_extensionsRegistered) {
      return;
    }
    _extensionsRegistered = true;
    _registerServiceExtensions();
  }

  LottieDevToolsHandle register({
    String? debugLabel,
    LottieDevToolsProgressCallback? onScrub,
    LottieDevToolsSpeedCallback? onPlaybackSpeedChanged,
  }) {
    final id = 'lottie_${DateTime.now().microsecondsSinceEpoch}_${_handles.length}';
    final handle = LottieDevToolsHandle(
      id: id,
      debugLabel: debugLabel,
    )
      ..onScrub = onScrub
      ..onPlaybackSpeedChanged = onPlaybackSpeedChanged;
    _handles[id] = handle;
    _selectedId ??= id;
    return handle;
  }

  void unregister(LottieDevToolsHandle handle) {
    _handles.remove(handle.id);
    if (_selectedId == handle.id) {
      _selectedId = _handles.keys.isEmpty ? null : _handles.keys.first;
    }
  }

  void updateHandle(
    LottieDevToolsHandle handle, {
    LottieComposition? composition,
    LottieDelegates? delegates,
    double? progress,
    String? debugLabel,
  }) {
    if (composition != null) {
      handle.composition = composition;
      composition.performanceTrackingEnabled = true;
    }
    if (delegates != null) {
      handle.delegates = delegates;
    }
    if (progress != null) {
      handle.progress = progress.clamp(0.0, 1.0);
    }
    if (debugLabel != null) {
      handle.debugLabel = debugLabel;
    }
  }

  void reportRender(
    LottieDevToolsHandle handle, {
    required double renderMs,
    required bool usedGpuCache,
  }) {
    handle.reportFrame(renderMs: renderMs, usedGpuCache: usedGpuCache);
  }

  LottieDevToolsState snapshot() {
    return LottieDevToolsState(
      instances: _handles.values.map((handle) => handle.toSnapshot()).toList(),
      selectedId: _selectedId,
    );
  }

  void _registerServiceExtensions() {
    developer.registerExtension('ext.lottie_plus.getState', (
      method,
      parameters,
    ) async {
      return developer.ServiceExtensionResponse.result(
        json.encode(snapshot().toJson()),
      );
    });

    developer.registerExtension('ext.lottie_plus.selectInstance', (
      method,
      parameters,
    ) async {
      final id = parameters['id'];
      if (id != null && _handles.containsKey(id)) {
        _selectedId = id;
      }
      return developer.ServiceExtensionResponse.result(
        json.encode({'selectedId': _selectedId}),
      );
    });

    developer.registerExtension('ext.lottie_plus.setPlaybackSpeed', (
      method,
      parameters,
    ) async {
      final id = parameters['id'] ?? _selectedId;
      final speed = double.tryParse(parameters['speed'] ?? '') ?? 1.0;
      final handle = id == null ? null : _handles[id];
      handle?.setPlaybackSpeed(speed);
      return developer.ServiceExtensionResponse.result(
        json.encode({'playbackSpeed': handle?.playbackSpeed ?? speed}),
      );
    });

    developer.registerExtension('ext.lottie_plus.scrubTo', (
      method,
      parameters,
    ) async {
      final id = parameters['id'] ?? _selectedId;
      final progress = double.tryParse(parameters['progress'] ?? '') ?? 0.0;
      final handle = id == null ? null : _handles[id];
      handle?.scrubTo(progress);
      return developer.ServiceExtensionResponse.result(
        json.encode({'progress': handle?.progress ?? progress}),
      );
    });
  }
}

int _currentFrame(LottieComposition composition, double progress) {
  return (composition.startFrame + composition.durationFrames * progress)
      .round();
}

String? _currentMarker(LottieComposition composition, double progress) {
  for (final marker in composition.markers) {
    if (progress >= marker.start && progress <= marker.end) {
      return marker.name;
    }
  }
  return null;
}

List<LottieDevToolsMarker> _markersFor(LottieComposition? composition) {
  if (composition == null) {
    return const [];
  }
  return composition.markers
      .map(
        (marker) => LottieDevToolsMarker(
          name: marker.name,
          start: marker.start,
          end: marker.end,
        ),
      )
      .toList();
}

List<LottieDevToolsLayer> _layersFor(LottieComposition? composition) {
  if (composition == null) {
    return const [];
  }

  final layersById = {for (final layer in composition.layers) layer.id: layer};
  int depthFor(Layer layer) {
    var depth = 0;
    var parentId = layer.parentId;
    while (parentId != 0 && layersById.containsKey(parentId)) {
      depth++;
      parentId = layersById[parentId]!.parentId;
    }
    return depth;
  }

  return composition.layers
      .map(
        (layer) => LottieDevToolsLayer(
          id: layer.id,
          name: layer.name,
          parentId: layer.parentId,
          type: layer.layerType.name,
          hidden: layer.isHidden,
          depth: depthFor(layer),
        ),
      )
      .toList();
}

List<LottieDevToolsImage> _imagesFor(LottieComposition? composition) {
  if (composition == null) {
    return const [];
  }

  return composition.images.entries
      .map(
        (entry) => LottieDevToolsImage(
          id: entry.key,
          fileName: entry.value.fileName,
          width: entry.value.width,
          height: entry.value.height,
          memoryBytes: entry.value.width * entry.value.height * 4,
        ),
      )
      .toList();
}

int _memoryBytesFor(LottieComposition? composition) {
  if (composition == null) {
    return 0;
  }
  var bytes = 0;
  for (final image in composition.images.values) {
    bytes += image.width * image.height * 4;
  }
  bytes += math.max(
    0,
    composition.bounds.width * composition.bounds.height * 4,
  );
  return bytes;
}

LottieDevToolsDelegateInfo? _delegatesFor(LottieDelegates? delegates) {
  if (delegates == null) {
    return null;
  }

  final summary =
      delegates.values
          ?.map((delegate) {
            final path = delegate.keyPath.join(' / ');
            return '$path (${delegate.property})';
          })
          .take(8)
          .toList() ??
      const [];

  return LottieDevToolsDelegateInfo(
    hasTextDelegate: delegates.text != null,
    hasTextStyleDelegate: delegates.textStyle != null,
    hasImageDelegate: delegates.image != null,
    valueDelegateCount: delegates.values?.length ?? 0,
    valueDelegateSummary: summary,
  );
}

/// Initializes DevTools integration for debug and profile builds.
class LottieDevTools {
  LottieDevTools._();

  /// Ensures VM service extensions are registered.
  static void ensureInitialized() {
    LottieDevToolsRegistry.instance.ensureInitialized();
  }

  /// Whether DevTools integration is active in this build mode.
  static bool get isSupported => kDebugMode || kProfileMode;

  /// Latest runtime snapshot from the connected app.
  static LottieDevToolsState get state =>
      LottieDevToolsRegistry.instance.snapshot();
}
