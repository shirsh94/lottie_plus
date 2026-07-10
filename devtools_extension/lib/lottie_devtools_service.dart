import 'dart:async';

import 'package:devtools_extensions/devtools_extensions.dart';

import 'models.dart';

class LottieDevToolsService {
  Future<LottieDevToolsState?> fetchState() async {
    if (!serviceManager.connectedState.value.connected) {
      return null;
    }

    try {
      final response = await serviceManager.callServiceExtensionOnMainIsolate(
        'ext.lottie_plus.getState',
      );
      final json = response.json;
      if (json == null) {
        return null;
      }
      return LottieDevToolsState.fromJson(Map<String, Object?>.from(json));
    } catch (_) {
      return null;
    }
  }

  Future<void> selectInstance(String id) async {
    await serviceManager.callServiceExtensionOnMainIsolate(
      'ext.lottie_plus.selectInstance',
      args: {'id': id},
    );
  }

  Future<void> setPlaybackSpeed(String id, double speed) async {
    await serviceManager.callServiceExtensionOnMainIsolate(
      'ext.lottie_plus.setPlaybackSpeed',
      args: {'id': id, 'speed': speed.toString()},
    );
  }

  Future<void> scrubTo(String id, double progress) async {
    await serviceManager.callServiceExtensionOnMainIsolate(
      'ext.lottie_plus.scrubTo',
      args: {'id': id, 'progress': progress.toString()},
    );
  }

  String formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String formatMs(double ms) => '${ms.toStringAsFixed(2)} ms';
}
