import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class HeroDemoHome extends StatefulWidget {
  const HeroDemoHome({super.key});

  @override
  State<HeroDemoHome> createState() => _HeroDemoHomeState();
}

class _HeroDemoHomeState extends State<HeroDemoHome>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  LottieComposition? _composition;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoPage(
      title: 'Hero Transitions',
      subtitle:
          'Tap the logo to push a detail route. [Hero] keeps frame '
          'continuity during the flight animation.',
      child: DemoCard(
        child: Column(
          children: [
            LottieHero(
              tag: 'showcase-logo',
              composition: _composition,
              progress: _controller,
              child: Lottie.asset(
                ShowcaseAssets.logo,
                controller: _controller,
                height: 140,
                onLoaded: (composition) {
                  _composition = composition;
                  _controller
                    ..duration = composition.duration
                    ..repeat();
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => HeroDemoDetail(
                      composition: _composition,
                      controller: _controller,
                    ),
                  ),
                );
              },
              child: const Text('Open detail with Hero'),
            ),
          ],
        ),
      ),
    );
  }
}

class HeroDemoDetail extends StatelessWidget {
  const HeroDemoDetail({
    super.key,
    required this.composition,
    required this.controller,
  });

  final LottieComposition? composition;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hero detail')),
      body: Center(
        child: LottieHero(
          tag: 'showcase-logo',
          composition: composition,
          progress: controller,
          width: 240,
          height: 240,
          child: Lottie(
            composition: composition,
            controller: controller,
            width: 240,
            height: 240,
          ),
        ),
      ),
    );
  }
}
