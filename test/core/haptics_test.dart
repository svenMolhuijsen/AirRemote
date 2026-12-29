import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../helpers/helpers.dart';

void main() {
  late Mocks mocks;
  late List<String?> ticks;

  setUp(() {
    mocks = Mocks();
    ticks = [];
    Haptics.debugEnabledInTests = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            ticks.add(call.arguments as String?);
          }
          return null;
        });
  });

  tearDown(() {
    Haptics.debugEnabledInTests = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  const selection = 'HapticFeedbackType.selectionClick';
  const light = 'HapticFeedbackType.lightImpact';

  Future<void> pumpRemote(WidgetTester tester, RemoteMode mode) {
    when(() => mocks.mode.state).thenReturn(mode);
    return tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
  }

  testWidgets('left click is one light tap', (tester) async {
    await pumpRemote(tester, RemoteMode.trackpad);
    await tester.tap(find.text('Left click'));
    expect(ticks, [light]);
  });

  testWidgets('right click is two quick ticks', (tester) async {
    await pumpRemote(tester, RemoteMode.trackpad);
    await tester.tap(find.text('Right click'));
    expect(ticks, [selection]);
    await tester.pump(HapticPatterns.doubleTickGap);
    expect(ticks, [selection, selection]);
  });

  testWidgets('two-finger scrolling ticks once per detent', (tester) async {
    await pumpRemote(tester, RemoteMode.trackpad);
    final center = tester.getCenter(find.textContaining('Drag to move'));
    final first = await tester.startGesture(center);
    final second = await tester.startGesture(center + const Offset(40, 0));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await first.moveBy(const Offset(0, 6));
      await second.moveBy(const Offset(0, 6));
      await tester.pump();
    }
    await first.up();
    await second.up();

    // The gesture slop eats the first pixels, so count what was scrolled.
    final deltas = verify(
      () => mocks.pointer.scrollBy(captureAny(), captureAny()),
    ).captured.cast<double>();
    final travel = deltas.fold<double>(0, (sum, d) => sum + d.abs());
    final detents = travel ~/ HapticPatterns.scrollDetent;
    expect(detents, greaterThanOrEqualTo(3));
    expect(ticks, List.filled(detents, selection));
  });

  testWidgets('a joystick ticks when it reaches the rim', (tester) async {
    await pumpRemote(tester, RemoteMode.gamepad);
    final stick = find.byType(Joystick).first;
    final gesture = await tester.startGesture(tester.getCenter(stick));
    await gesture.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(ticks, isEmpty);
    await gesture.moveBy(const Offset(100, 0));
    await gesture.moveBy(const Offset(20, 0));
    await tester.pump();
    expect(ticks, [selection]);
    await gesture.up();

    // The right stick ticks too.
    await tester.drag(find.byType(Joystick).last, const Offset(-200, 0));
    expect(ticks, [selection, selection]);
  });

  testWidgets('connecting plays a soft da-dum', (tester) async {
    await tester.pumpScreen(
      mocks,
      Builder(
        builder: (context) => UnaButton(
          onPressed: () => HapticPatterns.connected(context),
          child: const Text('go'),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump(HapticPatterns.connectedGap);
    expect(ticks, [light, selection]);
  });

  testWidgets('a pattern stops when its widget is gone', (tester) async {
    await tester.pumpScreen(
      mocks,
      Builder(
        builder: (context) => UnaButton(
          onPressed: () => HapticPatterns.rightClick(context),
          child: const Text('go'),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(HapticPatterns.doubleTickGap);
    expect(ticks, [selection]);
  });
}
