import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../app.dart';
import '../widgets/demo_page.dart';

class PrefetchLottieCacheDemo extends StatefulWidget {
  const PrefetchLottieCacheDemo({super.key});

  @override
  State<PrefetchLottieCacheDemo> createState() => _PrefetchLottieCacheDemoState();
}

class _PrefetchLottieCacheDemoState extends State<PrefetchLottieCacheDemo> {
  SmartCacheStats? _stats;
  var _cached = false;
  var _loading = false;

  @override
  void initState() {
    super.initState();
    _stats = showcaseLottieCacheStats ?? Lottie.smartCache?.stats;
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final cached = await Lottie.isNetworkCached(showcaseNetworkUrl);
    if (mounted) {
      setState(() => _cached = cached);
    }
  }

  Future<void> _prefetch() async {
    setState(() => _loading = true);
    await Lottie.prefetchNetwork([showcaseNetworkUrl]);
    await _refreshStatus();
    if (mounted) {
      setState(() {
        _loading = false;
        _stats = showcaseLottieCacheStats ?? Lottie.smartCache?.stats;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    return DemoPage(
      title: 'Prefetch & Smart LottieCache',
      subtitle:
          'Warm network animations before they appear on screen. The smart '
          'cache persists bytes to disk for offline replay.',
      footer: FilledButton.icon(
        onPressed: _loading ? null : _prefetch,
        icon: _loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.cloud_download_outlined),
        label: Text(_loading ? 'Prefetching…' : 'Prefetch network animation'),
      ),
      child: Column(
        children: [
          DemoCard(
            child: SizedBox(
              height: 160,
              child: Lottie.network(
                showcaseNetworkUrl,
                animate: true,
                repeat: true,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 16),
          DemoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LottieCache status', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Text('Network cached: $_cached'),
                if (stats != null) ...[
                  Text('Memory hits: ${stats.cacheHits}'),
                  Text('Memory misses: ${stats.cacheMisses}'),
                  Text('Disk hits: ${stats.diskHits}'),
                  Text(
                    'Memory usage: ${(stats.memoryUsageBytes / 1024).toStringAsFixed(1)} KB',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
