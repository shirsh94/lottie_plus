import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import 'home_page.dart';

const showcaseNetworkUrl =
    'https://raw.githubusercontent.com/xvrh/lottie-flutter/master/example/assets/Mobilo/A.json';

/// Latest smart-cache stats updated by [runLottieShowcaseApp].
SmartCacheStats? showcaseLottieCacheStats;

void runLottieShowcaseApp() {
  WidgetsFlutterBinding.ensureInitialized();
  SmartCache.install(
    SmartCache(
      memory: 50.mb,
      disk: 200.mb,
      enablePreload: true,
      onStatsChanged: (stats) => showcaseLottieCacheStats = stats,
    ),
  );
  runApp(const LottieShowcaseApp());
}

class LottieShowcaseApp extends StatelessWidget {
  const LottieShowcaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C5CE7),
      brightness: Brightness.dark,
    );
    return MaterialApp(
      title: 'lottie_plus showcase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 0,
          color: colorScheme.surfaceContainerHighest,
        ),
      ),
      home: const ShowcaseHomePage(),
    );
  }
}
