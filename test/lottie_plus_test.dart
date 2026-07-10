import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie_plus/lottie_plus.dart';
import 'dart:typed_data';

void main() {
  test('asset constructor exposes interaction API', () {
    final widget = Lottie.asset(
      'like.json',
      interaction: Interaction.drag,
    );

    expect(widget.interaction, Interaction.drag);
  });

  testWidgets('drag interaction updates animation progress', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: Lottie(
            composition: null,
            animate: false,
            interaction: Interaction.drag,
          ),
        ),
      ),
    );

    expect(tester.widget<RawLottie>(find.byType(RawLottie)).progress, 0.0);

    await tester.dragFrom(const Offset(0, 50), const Offset(100, 0));
    await tester.pump();

    expect(tester.widget<RawLottie>(find.byType(RawLottie)).progress, 0.5);
  });

  testWidgets('gesture drag updates animation progress', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 200,
          height: 100,
          child: Lottie(
            composition: null,
            animate: false,
            gesture: LottieGesture.standard,
          ),
        ),
      ),
    );

    expect(tester.widget<RawLottie>(find.byType(RawLottie)).progress, 0.0);

    await tester.dragFrom(const Offset(0, 50), const Offset(100, 0));
    await tester.pump();

    expect(
      tester.widget<RawLottie>(find.byType(RawLottie)).progress,
      0.5,
    );
  });

  test('gesture presets expose product-style defaults', () {
    expect(LottieGesture.wallet.snap, isTrue);
    expect(LottieGesture.pull.axis, GestureAxis.vertical);
    expect(LottieGesture.scrub.bounce, isFalse);
  });

  test('asset constructor exposes gesture API', () {
    final widget = Lottie.asset(
      'like.json',
      gesture: const LottieGesture(
        dragToProgress: true,
        fling: true,
        bounce: true,
      ),
    );

    expect(widget.gesture?.fling, isTrue);
    expect(widget.gesture?.bounce, isTrue);
  });

  // test('animation script chains steps with then', () {
  //   final script = LottieAnimation.begin
  //       .then(LottieAnimationStep.loading)
  //       .then(LottieAnimationStep.success)
  //       .then(LottieAnimationStep.confetti)
  //       .then(LottieAnimationStep.scale)
  //       .then(LottieAnimationStep.reverse);
  //
  //   expect(script.steps, hasLength(5));
  //   expect(script.steps.first.marker, 'loading');
  //   expect(script.steps.last.reverse, isTrue);
  // });

  test('asset constructor exposes animation script API', () {
    final widget = Lottie.asset(
      'checkout.json',
      animation: LottieAnimation.begin.then(LottieAnimationStep.success),
    );

    expect(widget.animation?.steps, hasLength(1));
    expect(widget.animation?.steps.single.marker, 'success');
  });

  // test('state machine controller changes state', () {
  //   final controller = StateMachineController<LoginState>(
  //     LoginState.loading,
  //   );
  //
  //   controller.change(LoginState.success);
  //
  //   expect(controller.state, LoginState.success);
  // });
  //
  // test('state machine asset constructor exposes state API', () {
  //   final widget = StateMachine.asset(
  //     'login.json',
  //     state: LoginState.loading,
  //     states: const {
  //       LoginState.loading: LottieState(marker: 'loading', loop: true),
  //       LoginState.success: LottieState(marker: 'success'),
  //     },
  //   );
  //
  //   expect(widget.state, LoginState.loading);
  //   expect(widget.states[LoginState.loading]?.loop, isTrue);
  // });

  testWidgets('timeline scrubs animation progress', (tester) async {
    late AnimationController animation;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: _TimelineHarness(
          builder: (controller) {
            animation = controller;
            return LottieTimeline(
              animation: controller,
              showPreview: false,
              showMarkers: false,
              showLoopRegion: false,
            );
          },
        ),
      ),
    );

    await tester.tapAt(tester.getCenter(find.byType(CustomPaint)));
    await tester.pump();

    expect(animation.value, moreOrLessEquals(0.5, epsilon: 0.02));
  });

  testWidgets('timeline edits loop region', (tester) async {
    LottieLoopRegion? changedRegion;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: _TimelineHarness(
          builder:
              (controller) => LottieTimeline(
                animation: controller,
                showPreview: false,
                showMarkers: false,
                loopRegion: const LottieLoopRegion(0.2, 0.8),
                onLoopRegionChanged: (region) {
                  changedRegion = region;
                },
              ),
        ),
      ),
    );

    final track = tester.getRect(find.byType(CustomPaint));
    await tester.dragFrom(
      Offset(track.left + track.width * 0.2, track.center.dy),
      Offset(track.width * 0.2, 0),
    );
    await tester.pump();

    expect(changedRegion?.start, moreOrLessEquals(0.4, epsilon: 0.03));
    expect(changedRegion?.end, moreOrLessEquals(0.8, epsilon: 0.03));
  });

  testWidgets('inspector shows debug metrics', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: LottieInspector(enabled: true),
      ),
    );

    expect(find.text('Lottie Inspector'), findsOneWidget);
    expect(find.text('FPS'), findsOneWidget);
    expect(find.text('Layers'), findsOneWidget);
    expect(find.text('Memory'), findsOneWidget);
  });

  testWidgets('disabled inspector returns child', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: LottieInspector(enabled: false, child: Text('animation')),
      ),
    );

    expect(find.text('animation'), findsOneWidget);
    expect(find.text('Lottie Inspector'), findsNothing);
  });

  test('composer controller advances and restarts', () {
    final controller = ComposerController();

    controller.next();
    expect(controller.index, 0);

    controller.jumpTo(2);
    expect(controller.index, 2);

    controller.restart();
    expect(controller.index, 0);
    expect(controller.isComplete, isFalse);
  });

  test('composer clip exposes playback options', () {
    final clip = ComposerClip(
      lottie: MemoryLottie(_minimalLottieBytes),
      loopUntilAdvance: true,
      layered: true,
      overlap: Duration(milliseconds: 250),
    );

    expect(clip.loopUntilAdvance, isTrue);
    expect(clip.layered, isTrue);
    expect(clip.overlap, const Duration(milliseconds: 250));
  });

  test('composer asset constructor exposes children API', () {
    final widget = Composer(
      children: [
        ComposerClip.asset(
          'loading.json',
          loopUntilAdvance: true,
        ),
        ComposerClip.asset('success.json'),
        ComposerClip.asset(
          'confetti.json',
          layered: true,
          overlap: const Duration(milliseconds: 400),
        ),
      ],
    );

    expect(widget.children, hasLength(3));
    expect(widget.children.first.loopUntilAdvance, isTrue);
    expect(widget.children.last.layered, isTrue);
  });

  testWidgets('composer rejects layered clip without base clip', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Composer(
          children: [
            ComposerClip(
              lottie: MemoryLottie(_minimalLottieBytes),
              layered: true,
            ),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isA<FlutterError>());
  });

  test('smart cache tracks hits and misses', () async {
    SmartCacheStats? latest;
    final cache = SmartCache(
      memory: 1.mb,
      disk: 0,
      onStatsChanged: (stats) {
        latest = stats;
      },
    );
    SmartCache.install(cache);

    final provider = MemoryLottie(_minimalLottieBytes);
    await provider.load();
    await provider.load();

    expect(latest?.cacheHits, 1);
    expect(latest?.cacheMisses, 1);
    expect(latest?.memoryUsageBytes, greaterThan(0));

    SmartCache.uninstall();
  });

  test('cache size helpers convert megabytes to bytes', () {
    expect(50.mb, 50 * 1024 * 1024);
    expect(1.5.mb, (1.5 * 1024 * 1024).round());
  });

  test('theme generates color delegates', () {
    const theme = LottieTheme(
      fill: Color(0xFF0052CC),
      stroke: Color(0xFF003884),
      shadowColor: Color(0x660052CC),
    );

    final delegates = theme.toDelegates();
    expect(delegates.values, isNotNull);
    expect(delegates.values, hasLength(3));
  });

  test('dark theme uses color transform delegates', () {
    final delegates = LottieTheme.dark.buildValueDelegates();
    expect(delegates, isNotEmpty);
    expect(delegates.every((delegate) => delegate.callback != null), isTrue);
  });

  test('asset constructor exposes theme API', () {
    final widget = Lottie.asset(
      'brand.json',
      theme: LottieTheme.brand(primary: Color(0xFF0052CC)),
    );

    expect(widget.theme?.fill, const Color(0xFF0052CC));
  });

  // test('devtools snapshot serializes and deserializes', () {
  //   const snapshot = DevToolsSnapshot(
  //     id: 'lottie_1',
  //     debugLabel: 'Hero',
  //     progress: 0.5,
  //     currentFrame: 30,
  //     totalFrames: 60,
  //     currentMarker: 'success',
  //     markers: [DevToolsMarker(name: 'success', start: 0.4, end: 0.8)],
  //     layers: [
  //       DevToolsLayer(
  //         id: 1,
  //         name: 'Layer 1',
  //         parentId: 0,
  //         type: 'shape',
  //         hidden: false,
  //         depth: 0,
  //       ),
  //     ],
  //     images: [
  //       DevToolsImage(
  //         id: 'img_0',
  //         fileName: 'image.png',
  //         width: 100,
  //         height: 100,
  //         memoryBytes: 40000,
  //       ),
  //     ],
  //     fps: 60,
  //     memoryBytes: 50000,
  //     cpuMs: 2.5,
  //     gpuMs: 1.1,
  //     delegates: DevToolsDelegateInfo(
  //       hasTextDelegate: true,
  //       valueDelegateCount: 2,
  //       valueDelegateSummary: ['Layer / fill (Color)'],
  //     ),
  //     playbackSpeed: 1.5,
  //     timeline: [
  //       DevToolsTimelineEvent(
  //         timestampMillis: 1000,
  //         frame: 30,
  //         marker: 'success',
  //         progress: 0.5,
  //       ),
  //     ],
  //   );
  //
  //   final restored = DevToolsSnapshot.fromJson(snapshot.toJson());
  //   expect(restored.id, snapshot.id);
  //   expect(restored.currentFrame, 30);
  //   expect(restored.markers, hasLength(1));
  //   expect(restored.layers.first.name, 'Layer 1');
  //   expect(restored.delegates?.hasTextDelegate, isTrue);
  // });
  //
  // test('devtools registry registers handles in debug mode', () {
  //   DevTools.ensureInitialized();
  //   final handle = DevToolsRegistry.instance.register(
  //     debugLabel: 'Test',
  //   );
  //   expect(handle.id, startsWith('lottie_'));
  //   expect(DevTools.state.instances, isNotEmpty);
  //   DevToolsRegistry.instance.unregister(handle);
  // });

  test('asset constructor exposes marker controller API', () {
    final controller = MarkerController();
    final widget = Lottie.asset(
      'success.json',
      markerController: controller,
      onMarkerReached: (_) {},
      onLoopComplete: () {},
      onSegmentFinished: () {},
      analyticsId: 'checkout',
    );

    expect(widget.markerController, controller);
    expect(widget.analyticsId, 'checkout');
  });

  test('analytics tracks completion and abandonment rates', () {
    final analytics = LottieAnalytics();
    analytics.track(
      LottieAnalyticsEvent(
        animationId: 'checkout',
        type: LottieAnalyticsEventType.started,
      ),
    );
    analytics.track(
      LottieAnalyticsEvent(
        animationId: 'checkout',
        type: LottieAnalyticsEventType.completed,
      ),
    );
    expect(analytics.metrics.completionRate, 1.0);
    expect(analytics.metrics.abandonmentRate, 0.0);

    analytics.reset();
    analytics.track(
      LottieAnalyticsEvent(
        animationId: 'onboarding',
        type: LottieAnalyticsEventType.started,
      ),
    );
    analytics.track(
      LottieAnalyticsEvent(
        animationId: 'onboarding',
        type: LottieAnalyticsEventType.abandoned,
      ),
    );
    expect(analytics.metrics.abandonmentRate, 1.0);
  });

  // test('marker segment duration scales with composition length', () {
  //   const segment = MarkerSegment(0.25, 0.75);
  //   expect(segment.distance, 0.5);
  // });
}

final _minimalLottieBytes = Uint8List.fromList(<int>[
  123, 34, 118, 34, 58, 34, 53, 46, 53, 46, 55, 34, 44, 34, 102, 114, 34, 58,
  54, 48, 44, 34, 105, 112, 34, 58, 48, 44, 34, 111, 112, 34, 58, 54, 48, 44,
  34, 119, 34, 58, 49, 48, 48, 44, 34, 104, 34, 58, 49, 48, 48, 44, 34, 110,
  109, 34, 58, 34, 84, 101, 115, 116, 34, 44, 34, 100, 100, 100, 34, 58, 48,
  44, 34, 97, 115, 115, 101, 116, 115, 34, 58, 91, 93, 44, 34, 108, 97, 121,
  101, 114, 115, 34, 58, 91, 93, 125,
]);

enum LoginState { loading, success }

class _TimelineHarness extends StatefulWidget {
  const _TimelineHarness({required this.builder});

  final Widget Function(AnimationController controller) builder;

  @override
  State<_TimelineHarness> createState() => _TimelineHarnessState();
}

class _TimelineHarnessState extends State<_TimelineHarness>
    with TickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 300, child: widget.builder(controller));
  }
}
