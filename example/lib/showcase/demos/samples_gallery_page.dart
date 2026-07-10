import 'package:flutter/material.dart';
import 'package:lottie_plus/lottie_plus.dart';

import '../assets.dart';
import '../widgets/demo_page.dart';

class SamplesGalleryPage extends StatelessWidget {
  const SamplesGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sample animations')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: ShowcaseAssets.all.length,
        itemBuilder: (context, index) {
          final asset = ShowcaseAssets.all[index];
          final label = ShowcaseAssets.labels[asset] ?? asset;
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => _SampleDetailPage(
                      asset: asset,
                      label: label,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Expanded(
                      child: Lottie.asset(
                        asset,
                        animate: true,
                        repeat: true,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SampleDetailPage extends StatefulWidget {
  const _SampleDetailPage({required this.asset, required this.label});

  final String asset;
  final String label;

  @override
  State<_SampleDetailPage> createState() => _SampleDetailPageState();
}

class _SampleDetailPageState extends State<_SampleDetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.label)),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Lottie.asset(
                widget.asset,
                controller: _controller,
                onLoaded: (composition) {
                  _controller
                    ..duration = composition.duration
                    ..repeat();
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Slider(
              value: _controller.value,
              onChanged: (value) => _controller.value = value,
            ),
          ),
        ],
      ),
    );
  }
}
