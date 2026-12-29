import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/remote/presentation/widgets/gyro_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUpAll(() {
    registerFallbackValue(PointerButton.left);
    registerFallbackValue(GamepadButton.a);
    registerFallbackValue(GamepadStick.left);
    registerFallbackValue(SpecialKey.enter);
    registerFallbackValue(KeyModifier.ctrl);
    registerFallbackValue(RemoteMode.trackpad);
    registerFallbackValue(const DisconnectionRequested());
  });

  setUp(() => mocks = Mocks());

  Future<void> pumpRemote(WidgetTester tester, RemoteMode mode) {
    when(() => mocks.mode.state).thenReturn(mode);
    return tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
  }

  testWidgets('switches modes and disconnects', (tester) async {
    await pumpRemote(tester, RemoteMode.trackpad);

    await tester.tap(find.byIcon(PhosphorIconsRegular.gameController));
    verify(() => mocks.mode.select(RemoteMode.gamepad)).called(1);

    await tester.tap(find.byIcon(PhosphorIconsRegular.power));
    verify(() => mocks.connection.add(const DisconnectionRequested()))
        .called(1);
  });

  group('trackpad', () {
    testWidgets('drags, taps and clicks', (tester) async {
      await pumpRemote(tester, RemoteMode.trackpad);
      final pad = find.textContaining('Drag to move');

      await tester.drag(pad, const Offset(40, 20));
      verify(() => mocks.pointer.dragBy(any(), any())).called(greaterThan(0));

      await tester.tap(pad);
      await tester.tap(find.text('Left click'));
      await tester.tap(find.text('Right click'));
      await tester.pump(HapticPatterns.doubleTickGap);
      verify(() => mocks.pointer.click(PointerButton.left)).called(2);
      verify(() => mocks.pointer.click(PointerButton.right)).called(1);
    });

    testWidgets('scrolls with two fingers', (tester) async {
      await pumpRemote(tester, RemoteMode.trackpad);
      final center = tester.getCenter(find.textContaining('Drag to move'));

      final first = await tester.startGesture(center);
      final second = await tester.startGesture(center + const Offset(40, 0));
      await tester.pump();
      for (var i = 0; i < 5; i++) {
        await first.moveBy(const Offset(0, 10));
        await second.moveBy(const Offset(0, 10));
        await tester.pump();
      }
      await first.up();
      await second.up();

      verify(() => mocks.pointer.scrollBy(any(), any())).called(greaterThan(0));
    });
  });

  group('gyro', () {
    testWidgets('moves while shown and stops when leaving', (tester) async {
      await pumpRemote(tester, RemoteMode.gyro);
      verify(mocks.pointer.startGyro).called(1);
      verifyNever(mocks.pointer.stopGyro);

      await tester.pumpWidget(const SizedBox());
      verify(mocks.pointer.stopGyro).called(1);
    });

    Finder surface() => find.text('Tilt to move the cursor');

    testWidgets('a tap is a left click and moves on right after', (
      tester,
    ) async {
      await pumpRemote(tester, RemoteMode.gyro);
      await tester.tap(surface());
      await tester.pump(kDoubleTapTimeout);

      verify(mocks.pointer.pauseGyro).called(1);
      verify(() => mocks.pointer.click(PointerButton.left)).called(1);
      verify(mocks.pointer.resumeGyro).called(1);
      await tester.pump(GyroPanel.resumeDelay);
    });

    testWidgets('a double tap is a right click', (tester) async {
      await pumpRemote(tester, RemoteMode.gyro);
      await tester.tap(surface());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(surface());
      await tester.pump(HapticPatterns.doubleTickGap);

      verify(() => mocks.pointer.click(PointerButton.right)).called(1);
      verifyNever(() => mocks.pointer.click(PointerButton.left));
      await tester.pump(GyroPanel.resumeDelay);
    });

    testWidgets('press and hold selects until released', (tester) async {
      await pumpRemote(tester, RemoteMode.gyro);
      final hold = await tester.startGesture(tester.getCenter(surface()));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      verify(mocks.pointer.beginSelection).called(1);

      await hold.up();
      verify(mocks.pointer.endSelection).called(1);
      verifyNever(() => mocks.pointer.click(any()));
      await tester.pump(GyroPanel.resumeDelay);
    });

    testWidgets('shows the selection and keeps moving while selecting', (
      tester,
    ) async {
      when(() => mocks.pointer.state)
          .thenReturn(const PointerState(gyroActive: true, selecting: true));
      await pumpRemote(tester, RemoteMode.gyro);
      expect(find.text('Selecting… let go to drop'), findsOneWidget);

      // Letting go after a hold ends the selection without a delayed
      // resume: the pointer kept moving the whole time.
      final hold = await tester.startGesture(
        tester.getCenter(find.text('Selecting… let go to drop')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await hold.up();
      await tester.pump(GyroPanel.resumeDelay);
      verify(mocks.pointer.endSelection).called(1);
      verifyNever(mocks.pointer.resumeGyro);
    });

    testWidgets('moves again a moment after a finger lifts', (tester) async {
      await pumpRemote(tester, RemoteMode.gyro);
      final center = tester.getCenter(surface());

      // A drag is no tap, so only the delayed resume runs.
      final touch = await tester.startGesture(center);
      await touch.moveBy(const Offset(60, 0));
      await touch.up();
      verifyNever(mocks.pointer.resumeGyro);
      await tester.pump(GyroPanel.resumeDelay);
      verify(mocks.pointer.resumeGyro).called(1);

      final cancelled = await tester.startGesture(center);
      await cancelled.cancel();
      verify(mocks.pointer.endSelection).called(1);
      verify(mocks.pointer.resumeGyro).called(1);
      await tester.pump(kLongPressTimeout);
    });

    testWidgets('changes sensitivity', (tester) async {
      await pumpRemote(tester, RemoteMode.gyro);
      await tester.drag(find.byType(UnaSlider), const Offset(80, 0));
      verify(() => mocks.pointer.setSensitivity(any())).called(greaterThan(0));
    });
  });

  group('gamepad', () {
    testWidgets('presses, releases and cancels buttons', (tester) async {
      when(() => mocks.gamepad.state).thenReturn({GamepadButton.a});
      await pumpRemote(tester, RemoteMode.gamepad);

      await tester.tap(find.text('B'));
      verify(() => mocks.gamepad.press(GamepadButton.b)).called(1);
      verify(() => mocks.gamepad.release(GamepadButton.b)).called(1);

      await tester.tap(find.text('A'));
      verify(() => mocks.gamepad.press(GamepadButton.a)).called(1);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Start')),
      );
      await gesture.cancel();
      verify(() => mocks.gamepad.release(GamepadButton.start)).called(1);
    });

    testWidgets('moves both sticks and recentres them', (tester) async {
      await pumpRemote(tester, RemoteMode.gamepad);

      await tester.drag(find.byType(Joystick).first, const Offset(200, 0));
      await tester.drag(find.byType(Joystick).last, const Offset(0, 10));
      await tester.pump();

      final left = verify(
        () => mocks.gamepad.moveStick(
          GamepadStick.left,
          captureAny(),
          captureAny(),
        ),
      ).captured;
      // Pushed to the edge (x clamped to 1), then back to the centre.
      expect(left, contains(1.0));
      expect(left.sublist(left.length - 2), [0.0, 0.0]);
      verify(() => mocks.gamepad.moveStick(GamepadStick.right, any(), any()))
          .called(greaterThan(0));
    });
  });

  group('keyboard', () {
    testWidgets('sends typed text and special keys', (tester) async {
      when(() => mocks.keyboard.state).thenReturn({KeyModifier.ctrl});
      await pumpRemote(tester, RemoteMode.keyboard);

      await tester.enterText(find.byType(EditableText), 'hi');
      verify(() => mocks.keyboard.onTextChanged('', 'hi')).called(1);

      await tester.tap(find.text('Ctrl'));
      await tester.tap(find.text('Alt'));
      verify(() => mocks.keyboard.toggleModifier(KeyModifier.ctrl)).called(1);
      verify(() => mocks.keyboard.toggleModifier(KeyModifier.alt)).called(1);

      await tester.tap(find.text('Enter'));
      verify(() => mocks.keyboard.pressKey(SpecialKey.enter)).called(1);
    });
  });
}
