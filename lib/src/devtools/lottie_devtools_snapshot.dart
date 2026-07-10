/// Serializable DevTools snapshot for one active Lottie instance.
class LottieDevToolsSnapshot {
  const LottieDevToolsSnapshot({
    required this.id,
    this.debugLabel,
    required this.progress,
    required this.currentFrame,
    required this.totalFrames,
    this.currentMarker,
    this.markers = const [],
    this.layers = const [],
    this.images = const [],
    required this.fps,
    required this.memoryBytes,
    required this.cpuMs,
    required this.gpuMs,
    this.delegates,
    required this.playbackSpeed,
    this.timeline = const [],
  });

  final String id;
  final String? debugLabel;
  final double progress;
  final int currentFrame;
  final int totalFrames;
  final String? currentMarker;
  final List<LottieDevToolsMarker> markers;
  final List<LottieDevToolsLayer> layers;
  final List<LottieDevToolsImage> images;
  final double fps;
  final int memoryBytes;
  final double cpuMs;
  final double gpuMs;
  final LottieDevToolsDelegateInfo? delegates;
  final double playbackSpeed;
  final List<LottieDevToolsTimelineEvent> timeline;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'debugLabel': debugLabel,
      'progress': progress,
      'currentFrame': currentFrame,
      'totalFrames': totalFrames,
      'currentMarker': currentMarker,
      'markers': markers.map((marker) => marker.toJson()).toList(),
      'layers': layers.map((layer) => layer.toJson()).toList(),
      'images': images.map((image) => image.toJson()).toList(),
      'fps': fps,
      'memoryBytes': memoryBytes,
      'cpuMs': cpuMs,
      'gpuMs': gpuMs,
      'delegates': delegates?.toJson(),
      'playbackSpeed': playbackSpeed,
      'timeline': timeline.map((event) => event.toJson()).toList(),
    };
  }

  factory LottieDevToolsSnapshot.fromJson(Map<String, Object?> json) {
    return LottieDevToolsSnapshot(
      id: json['id'] as String? ?? '',
      debugLabel: json['debugLabel'] as String?,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      currentFrame: (json['currentFrame'] as num?)?.toInt() ?? 0,
      totalFrames: (json['totalFrames'] as num?)?.toInt() ?? 0,
      currentMarker: json['currentMarker'] as String?,
      markers: _markerList(json['markers']),
      layers: _layerList(json['layers']),
      images: _imageList(json['images']),
      fps: (json['fps'] as num?)?.toDouble() ?? 0.0,
      memoryBytes: (json['memoryBytes'] as num?)?.toInt() ?? 0,
      cpuMs: (json['cpuMs'] as num?)?.toDouble() ?? 0.0,
      gpuMs: (json['gpuMs'] as num?)?.toDouble() ?? 0.0,
      delegates: json['delegates'] == null
          ? null
          : LottieDevToolsDelegateInfo.fromJson(
              Map<String, Object?>.from(json['delegates'] as Map),
            ),
      playbackSpeed: (json['playbackSpeed'] as num?)?.toDouble() ?? 1.0,
      timeline: _timelineList(json['timeline']),
    );
  }
}

List<LottieDevToolsMarker> _markerList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value
      .whereType<Map>()
      .map((item) => LottieDevToolsMarker.fromJson(Map<String, Object?>.from(item)))
      .toList();
}

List<LottieDevToolsLayer> _layerList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value
      .whereType<Map>()
      .map((item) => LottieDevToolsLayer.fromJson(Map<String, Object?>.from(item)))
      .toList();
}

List<LottieDevToolsImage> _imageList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value
      .whereType<Map>()
      .map((item) => LottieDevToolsImage.fromJson(Map<String, Object?>.from(item)))
      .toList();
}

List<LottieDevToolsTimelineEvent> _timelineList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value
      .whereType<Map>()
      .map(
        (item) => LottieDevToolsTimelineEvent.fromJson(
          Map<String, Object?>.from(item),
        ),
      )
      .toList();
}

class LottieDevToolsMarker {
  const LottieDevToolsMarker({
    required this.name,
    required this.start,
    required this.end,
  });

  final String name;
  final double start;
  final double end;

  Map<String, Object?> toJson() {
    return {'name': name, 'start': start, 'end': end};
  }

  factory LottieDevToolsMarker.fromJson(Map<String, Object?> json) {
    return LottieDevToolsMarker(
      name: json['name'] as String? ?? '',
      start: (json['start'] as num?)?.toDouble() ?? 0.0,
      end: (json['end'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LottieDevToolsLayer {
  const LottieDevToolsLayer({
    required this.id,
    required this.name,
    required this.parentId,
    required this.type,
    required this.hidden,
    required this.depth,
  });

  final int id;
  final String name;
  final int parentId;
  final String type;
  final bool hidden;
  final int depth;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'name': name,
      'parentId': parentId,
      'type': type,
      'hidden': hidden,
      'depth': depth,
    };
  }

  factory LottieDevToolsLayer.fromJson(Map<String, Object?> json) {
    return LottieDevToolsLayer(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      parentId: (json['parentId'] as num?)?.toInt() ?? 0,
      type: json['type'] as String? ?? '',
      hidden: json['hidden'] as bool? ?? false,
      depth: (json['depth'] as num?)?.toInt() ?? 0,
    );
  }
}

class LottieDevToolsImage {
  const LottieDevToolsImage({
    required this.id,
    required this.fileName,
    required this.width,
    required this.height,
    required this.memoryBytes,
  });

  final String id;
  final String fileName;
  final int width;
  final int height;
  final int memoryBytes;

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'width': width,
      'height': height,
      'memoryBytes': memoryBytes,
    };
  }

  factory LottieDevToolsImage.fromJson(Map<String, Object?> json) {
    return LottieDevToolsImage(
      id: json['id'] as String? ?? '',
      fileName: json['fileName'] as String? ?? '',
      width: (json['width'] as num?)?.toInt() ?? 0,
      height: (json['height'] as num?)?.toInt() ?? 0,
      memoryBytes: (json['memoryBytes'] as num?)?.toInt() ?? 0,
    );
  }
}

class LottieDevToolsDelegateInfo {
  const LottieDevToolsDelegateInfo({
    this.hasTextDelegate = false,
    this.hasTextStyleDelegate = false,
    this.hasImageDelegate = false,
    this.valueDelegateCount = 0,
    this.valueDelegateSummary = const [],
  });

  final bool hasTextDelegate;
  final bool hasTextStyleDelegate;
  final bool hasImageDelegate;
  final int valueDelegateCount;
  final List<String> valueDelegateSummary;

  Map<String, Object?> toJson() {
    return {
      'hasTextDelegate': hasTextDelegate,
      'hasTextStyleDelegate': hasTextStyleDelegate,
      'hasImageDelegate': hasImageDelegate,
      'valueDelegateCount': valueDelegateCount,
      'valueDelegateSummary': valueDelegateSummary,
    };
  }

  factory LottieDevToolsDelegateInfo.fromJson(Map<String, Object?> json) {
    return LottieDevToolsDelegateInfo(
      hasTextDelegate: json['hasTextDelegate'] as bool? ?? false,
      hasTextStyleDelegate: json['hasTextStyleDelegate'] as bool? ?? false,
      hasImageDelegate: json['hasImageDelegate'] as bool? ?? false,
      valueDelegateCount: (json['valueDelegateCount'] as num?)?.toInt() ?? 0,
      valueDelegateSummary: (json['valueDelegateSummary'] as List?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
    );
  }
}

class LottieDevToolsTimelineEvent {
  const LottieDevToolsTimelineEvent({
    required this.timestampMillis,
    required this.frame,
    this.marker,
    required this.progress,
  });

  final int timestampMillis;
  final int frame;
  final String? marker;
  final double progress;

  Map<String, Object?> toJson() {
    return {
      'timestampMillis': timestampMillis,
      'frame': frame,
      'marker': marker,
      'progress': progress,
    };
  }

  factory LottieDevToolsTimelineEvent.fromJson(Map<String, Object?> json) {
    return LottieDevToolsTimelineEvent(
      timestampMillis: (json['timestampMillis'] as num?)?.toInt() ?? 0,
      frame: (json['frame'] as num?)?.toInt() ?? 0,
      marker: json['marker'] as String?,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Aggregate DevTools payload returned to the extension.
class LottieDevToolsState {
  const LottieDevToolsState({
    required this.instances,
    this.selectedId,
  });

  final List<LottieDevToolsSnapshot> instances;
  final String? selectedId;

  Map<String, Object?> toJson() {
    return {
      'instances': instances.map((instance) => instance.toJson()).toList(),
      'selectedId': selectedId,
    };
  }

  factory LottieDevToolsState.fromJson(Map<String, Object?> json) {
    final instances = (json['instances'] as List?)
            ?.whereType<Map>()
            .map(
              (item) => LottieDevToolsSnapshot.fromJson(
                Map<String, Object?>.from(item),
              ),
            )
            .toList() ??
        const <LottieDevToolsSnapshot>[];
    return LottieDevToolsState(
      instances: instances,
      selectedId: json['selectedId'] as String?,
    );
  }
}
