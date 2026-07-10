import 'package:devtools_extensions/devtools_extensions.dart';
import 'package:flutter/material.dart';

import 'lottie_devtools_panel.dart';

void main() {
  runApp(const LottiePlusDevToolsExtension());
}

class LottiePlusDevToolsExtension extends StatelessWidget {
  const LottiePlusDevToolsExtension({super.key});

  @override
  Widget build(BuildContext context) {
    return const DevToolsExtension(
      child: LottieDevToolsPanel(),
    );
  }
}
