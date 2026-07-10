import 'package:flutter_test/flutter_test.dart';
import 'package:lottie_example/showcase/app.dart';

void main() {
  testWidgets('Main sample', (tester) async {
    await tester.pumpWidget(const LottieShowcaseApp());
    await tester.pump();
  });
}
