import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'core/composition.dart';
import 'lottie_widget.dart';
import 'providers/lottie_provider.dart';
import 'providers/network_provider.dart';
import 'cache/smart_cache/lottie_smart_cache.dart';

/// Prefetches network Lottie animations for faster display and offline replay.
class LottiePrefetch {
  LottiePrefetch._();

  /// Downloads and caches [urls] using the active cache (including smart disk).
  static Future<void> network(
    Iterable<String> urls, {
    http.Client? client,
    Map<String, String>? headers,
    LottieDecoder? decoder,
  }) async {
    final providers = urls.map(
      (url) => NetworkLottie(
        url,
        client: client,
        headers: headers,
        decoder: decoder,
      ),
    );

    final smartCache = SmartCache.instance;
    if (smartCache != null) {
      await smartCache.preload(providers);
      return;
    }

    await Future.wait(providers.map((provider) => provider.load()));
  }

  /// Returns whether [url] is available from memory or disk cache.
  static Future<bool> isNetworkAvailable(String url) async {
    final provider = NetworkLottie(url);
    final smartCache = SmartCache.instance;
    if (smartCache != null) {
      return smartCache.containsCached(provider);
    }
    try {
      await provider.load();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Returns cached raw bytes for [url], if available offline.
  static Future<Uint8List?> networkBytes(String url) async {
    final provider = NetworkLottie(url);
    final smartCache = SmartCache.instance;
    if (smartCache != null) {
      if (await smartCache.containsCached(provider)) {
        return smartCache.sourceBytesFor(provider);
      }
      return null;
    }
    try {
      await provider.load();
      return smartCache?.sourceBytesFor(provider);
    } catch (_) {
      return null;
    }
  }
}
