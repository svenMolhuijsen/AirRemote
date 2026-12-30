import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/core/input/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../helpers/helpers.dart';

void main() {
  const crisp = MethodChannel('airremote/haptics');
  late Mocks mocks;
  late List<String?> ticks;
  late List<String> feels;

  setUp(() {
    mocks = Mocks();
    ticks = [];
    feels = [];
    Haptics.debugEnabledInTests = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(crisp, (call) async {
          feels.add(call.arguments as String);
          return null;
        });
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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(crisp, null);
  });

  const selection = 'HapticFeedbackType.selectionClick';
  const light = 'HapticFeedbackType.lightImpact';

  Future<void> pumpRemote(WidgetTester tester, RemoteMode mode) {
    when(() => mocks.mode.state).thenReturn(RemoteModeState(mode: mode));
    return tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
  }

  testWidgets('left click is one light tap', (tester) async {
    await pumpRemote(tester, RemoteMode.pointer);
    await tester.tap(find.text('Left click'));
    expect(ticks, [light]);
  });

  testWidgets('right click is two quick ticks', (tester) async {
    await pumpRemote(tester, RemoteMode.pointer);
    await tester.tap(find.text('Right click'));
    expect(feels, ['DOUBLE']);
  });

  testWidgets('two-finger scrolling ticks once per detent', (tester) async {
    await pumpRemote(tester, RemoteMode.pointer);
    final center = tester.getCenter(find.textContaining('Tilt or drag'));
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

  Widget button(void Function(BuildContext) onPressed) => Builder(
    builder: (context) =>
        UnaButton(onPressed: () => onPressed(context), child: const Text('go')),
  );

  testWidgets('connecting plays a click and a tick', (tester) async {
    await tester.pumpScreen(mocks, button(HapticPatterns.connected));
    await tester.tap(find.text('go'));
    expect(feels, ['CONFIRM']);
  });

  testWidgets('every crisp feel goes to the phone', (tester) async {
    await tester.pumpScreen(
      mocks,
      button((context) {
        Crisp.reject(context);
        Crisp.heavy(context);
      }),
    );
    await tester.tap(find.text('go'));
    expect(feels, ['REJECT', 'HEAVY']);
  });

  testWidgets('crisp feels stay quiet with haptics off', (tester) async {
    Haptics.debugEnabledInTests = false;
    await tester.pumpScreen(mocks, button(Crisp.double));
    await tester.tap(find.text('go'));
    expect(feels, isEmpty);
  });

  testWidgets('without a native side a feel does nothing', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(crisp, null);
    await tester.pumpScreen(mocks, button(Crisp.confirm));
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('withTap clicks before the action, and keeps null', (
    tester,
  ) async {
    var ran = false;
    late BuildContext captured;
    await tester.pumpScreen(
      mocks,
      Builder(
        builder: (context) {
          captured = context;
          return const SizedBox();
        },
      ),
    );
    expect(withTap(captured, null), isNull);
    withTap(captured, () => ran = true)!();
    expect(ran, isTrue);
    expect(ticks, [light]);
  });
}
