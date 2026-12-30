import 'dart:async';

import 'package:air_remote/core/input/remote_mode.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/gestures/pointer_gestures.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/remote/presentation/widgets/joystick.dart';
import 'package:air_remote/features/remote/presentation/widgets/key_strip.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_panel.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/view/settings_page.dart';
import 'package:bloc_test/bloc_test.dart';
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
    registerFallbackValue(RemoteMode.pointer);
    registerFallbackValue(const DisconnectionRequested());
  });

  setUp(() => mocks = Mocks());

  Future<void> pumpRemote(WidgetTester tester, RemoteMode mode) {
    when(() => mocks.mode.state).thenReturn(RemoteModeState(mode: mode));
    return tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
  }

  testWidgets('switches modes and disconnects', (tester) async {
    await pumpRemote(tester, RemoteMode.pointer);

    await tester.tap(modeTab(PhosphorIconsRegular.gameController));
    verify(() => mocks.mode.select(RemoteMode.gamepad)).called(1);

    await tester.tap(find.byIcon(PhosphorIconsRegular.gear));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SettingsPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(SettingsPage))).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // The arrow and Android's back both end the connection.
    expect(find.byIcon(PhosphorIconsRegular.power), findsNothing);
    await tester.tap(find.byIcon(PhosphorIconsRegular.arrowLeft));
    await tester.binding.handlePopRoute();
    await tester.pump();
    verify(() => mocks.connection.add(const DisconnectionRequested()))
        .called(2);
  });

  group('pointer', () {
    Finder surface() => find.textContaining('Tilt or drag');

    testWidgets('the gyro runs while the mouse is shown', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      verify(mocks.pointer.show).called(1);
      await tester.pumpWidget(const SizedBox());
      verify(mocks.pointer.hide).called(1);
    });

    testWidgets('a still tap clicks when the finger lifts', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      final touch = await tester.startGesture(tester.getCenter(surface()));
      // A little jitter stays inside the slop and is held back.
      await touch.moveBy(const Offset(3, 2));
      verifyNever(() => mocks.pointer.click(any()));
      await touch.up();

      verify(() => mocks.pointer.click(PointerButton.left)).called(1);
      verifyNever(() => mocks.pointer.dragBy(any(), any()));
    });

    testWidgets('dragging moves the pointer and does not click', (
      tester,
    ) async {
      await pumpRemote(tester, RemoteMode.pointer);
      final touch = await tester.startGesture(tester.getCenter(surface()));
      await touch.moveBy(const Offset(5, 0));
      await touch.moveBy(const Offset(5, 0));
      await touch.moveBy(const Offset(4, 3));
      await touch.up();

      // The held-back 10 px arrive in one go, then each move follows.
      verifyInOrder([
        () => mocks.pointer.dragBy(10, 0),
        () => mocks.pointer.dragBy(4, 3),
      ]);
      verifyNever(() => mocks.pointer.click(any()));
      verifyNever(mocks.pointer.beginSelection);
    });

    testWidgets('holding still selects until the finger lifts', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      final touch = await tester.startGesture(tester.getCenter(surface()));
      await tester.pump(PointerGestures.holdDelay);
      verify(mocks.pointer.beginSelection).called(1);
      expect(find.text('Selecting… let go to drop'), findsOneWidget);

      // While selecting, the finger drags the selection along.
      await touch.moveBy(const Offset(20, 0));
      await touch.moveBy(const Offset(5, 0));
      await touch.up();
      await tester.pump();

      verify(() => mocks.pointer.dragBy(any(), any())).called(2);
      verify(mocks.pointer.endSelection).called(1);
      verifyNever(() => mocks.pointer.click(any()));
      expect(find.textContaining('Tilt or drag'), findsOneWidget);
    });

    testWidgets('a cancelled hold lets go without a click', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      final touch = await tester.startGesture(tester.getCenter(surface()));
      await tester.pump(PointerGestures.holdDelay);
      await touch.cancel();
      await tester.pump();

      verify(mocks.pointer.endSelection).called(1);
      verifyNever(() => mocks.pointer.click(any()));

      // A cancel without a selection does nothing.
      final other = await tester.startGesture(tester.getCenter(surface()));
      await other.cancel();
      verifyNever(mocks.pointer.endSelection);
    });

    testWidgets('two fingers scroll and do not click', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      final center = tester.getCenter(surface());
      final first = await tester.startGesture(center);
      final second = await tester.startGesture(center + const Offset(40, 0));
      await first.moveBy(const Offset(0, 10));
      await second.moveBy(const Offset(0, 10));
      await second.up();
      // Moves from a finger that was never seen are ignored.
      await tester.sendEventToBinding(
        const PointerMoveEvent(pointer: 99, position: Offset(1, 1)),
      );
      await first.up();
      await tester.pump(PointerGestures.holdDelay);

      verify(() => mocks.pointer.scrollBy(0, 5)).called(2);
      verifyNever(() => mocks.pointer.click(any()));
      verifyNever(() => mocks.pointer.dragBy(any(), any()));
      verifyNever(mocks.pointer.beginSelection);
    });

    testWidgets('the buttons click left and right', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      await tester.tap(find.text('Left click'));
      await tester.tap(find.text('Right click'));

      verify(() => mocks.pointer.click(PointerButton.left)).called(1);
      verify(() => mocks.pointer.click(PointerButton.right)).called(1);
    });

    testWidgets('the air mouse button pauses and resumes for now', (
      tester,
    ) async {
      await pumpRemote(tester, RemoteMode.pointer);
      await tester.tap(find.byIcon(PhosphorIconsRegular.compass));
      verify(() => mocks.pointer.setGyroPaused(paused: true)).called(1);
      // A pause leaves the setting alone.
      verifyNever(
        () => mocks.settings.setGyroEnabled(value: any(named: 'value')),
      );
    });

    testWidgets('a paused air mouse shows a pause icon and resumes', (
      tester,
    ) async {
      when(() => mocks.pointer.state)
          .thenReturn(const PointerState(gyroPaused: true));
      await pumpRemote(tester, RemoteMode.pointer);
      await tester.tap(find.byIcon(PhosphorIconsRegular.pause));
      verify(() => mocks.pointer.setGyroPaused(paused: false)).called(1);
    });

    testWidgets('with the air mouse off the button and the tilt hint go', (
      tester,
    ) async {
      when(() => mocks.settings.state).thenReturn(
        const SettingsState(settings: AppSettings(gyroEnabled: false)),
      );
      await pumpRemote(tester, RemoteMode.pointer);
      expect(find.byIcon(PhosphorIconsRegular.compass), findsNothing);
      expect(find.textContaining('Tilt or drag'), findsNothing);
      expect(find.textContaining('Drag to move'), findsOneWidget);
    });

    testWidgets('the keyboard switch shows a small keyboard', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      expect(find.byType(EditableText), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(PointerPanel),
          matching: find.byIcon(PhosphorIconsRegular.keyboard),
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'ok');
      verify(() => mocks.keyboard.onTextChanged('', 'ok')).called(1);
      await tester.tap(find.text('Esc'));
      verify(() => mocks.keyboard.pressKey(SpecialKey.escape)).called(1);

      await tester.tap(
        find.descendant(
          of: find.byType(PointerPanel),
          matching: find.byIcon(PhosphorIconsRegular.keyboard),
        ),
      );
      await tester.pump();
      expect(find.byType(EditableText), findsNothing);
    });

    testWidgets('changes sensitivity', (tester) async {
      await pumpRemote(tester, RemoteMode.pointer);
      await tester.drag(find.byType(UnaSlider), const Offset(80, 0));
      verify(() => mocks.settings.setSensitivity(any())).called(greaterThan(0));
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
        tester.getCenter(find.byIcon(PhosphorIconsRegular.list)),
      );
      await gesture.cancel();
      verify(() => mocks.gamepad.release(GamepadButton.start)).called(1);
    });

    testWidgets('moves both sticks and recentres them', (tester) async {
      await pumpRemote(tester, RemoteMode.gamepad);

      // The controller is drawn a quarter turn clockwise, so moving down on
      // the screen is moving right on the stick.
      await tester.drag(find.byType(Joystick).first, const Offset(0, 200));
      await tester.drag(find.byType(Joystick).last, const Offset(10, 0));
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
    testWidgets('typing in the field is sent as it happens', (tester) async {
      await pumpRemote(tester, RemoteMode.keyboard);
      await tester.enterText(find.byType(EditableText), 'hi');
      verify(() => mocks.keyboard.onTextChanged('', 'hi')).called(1);
    });

    testWidgets("the keyboard's Enter is Enter on the host", (tester) async {
      await pumpRemote(tester, RemoteMode.keyboard);
      await tester.showKeyboard(find.byType(EditableText));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      verify(() => mocks.keyboard.pressKey(SpecialKey.enter)).called(1);
    });

    testWidgets('with the keyboard closed the keys are on the page', (
      tester,
    ) async {
      when(() => mocks.keyboard.state).thenReturn({KeyModifier.ctrl});
      await pumpRemote(tester, RemoteMode.keyboard);
      expect(find.byType(KeyStrip), findsOneWidget);
      expect(find.byType(KeyboardToolbar), findsNothing);
      // A sticking modifier is lit.
      expect(
        find.ancestor(of: find.text('Ctrl'), matching: find.byType(UnaButton)),
        findsOneWidget,
      );

      // The rows scroll sideways; bring each key into view first.
      for (final label in ['Ctrl', 'Alt', 'Enter', 'F12']) {
        await tester.ensureVisible(find.text(label));
        await tester.pump();
        await tester.tap(find.text(label));
      }
      verify(() => mocks.keyboard.toggleModifier(KeyModifier.ctrl)).called(1);
      verify(() => mocks.keyboard.toggleModifier(KeyModifier.alt)).called(1);
      verify(() => mocks.keyboard.pressKey(SpecialKey.enter)).called(1);
      verify(() => mocks.keyboard.pressKey(SpecialKey.f12)).called(1);
    });

    bool fieldFocused(WidgetTester tester) {
      final field = find.byType(EditableText);
      if (field.evaluate().isEmpty) return false;
      return tester.widget<EditableText>(field).focusNode.hasFocus;
    }

    testWidgets('pressing a key keeps the keyboard open', (tester) async {
      await pumpRemote(tester, RemoteMode.keyboard);
      await tester.pump();
      expect(fieldFocused(tester), isTrue);

      await tester.ensureVisible(find.text('Esc'));
      await tester.pump();
      await tester.tap(find.text('Esc'));
      await tester.pump();
      verify(() => mocks.keyboard.pressKey(SpecialKey.escape)).called(1);
      expect(fieldFocused(tester), isTrue);
    });

    testWidgets('leaving the keyboard page puts the keyboard away', (
      tester,
    ) async {
      final modes = StreamController<RemoteModeState>();
      addTearDown(modes.close);
      whenListen(
        mocks.mode,
        modes.stream,
        initialState: const RemoteModeState(mode: RemoteMode.keyboard),
      );
      await pumpRemote(tester, RemoteMode.keyboard);
      await tester.pump();
      expect(fieldFocused(tester), isTrue);

      modes.add(const RemoteModeState());
      await tester.pump();
      // At once, while the page is still sliding away.
      expect(fieldFocused(tester), isFalse);
      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('with the keyboard open the keys leave the page', (
      tester,
    ) async {
      await pumpRemote(tester, RemoteMode.keyboard);
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();
      expect(find.byType(KeyStrip), findsNothing);

      // The field hands una the bar to show on top of the keyboard. (una
      // reads the keyboard height from the platform, which a widget test
      // cannot raise, so the bar itself is tested on its own below.)
      final field = tester.widget<UnaTextField>(find.byType(UnaTextField));
      final bar = field.keyboardToolbarBuilder!(
        tester.element(find.byType(UnaTextField)),
      );
      expect(bar, isA<KeyboardToolbar>());
    });

    testWidgets('the bar on the keyboard has the keys and closes it', (
      tester,
    ) async {
      await tester.pumpScreen(
        mocks,
        const Column(
          children: [UnaTextField(autofocus: true), KeyboardToolbar()],
        ),
      );
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNotNull);

      await tester.ensureVisible(find.text('Esc'));
      await tester.pump();
      await tester.tap(find.text('Esc'));
      verify(() => mocks.keyboard.pressKey(SpecialKey.escape)).called(1);

      // The key to put the keyboard away sits outside the scrolling rows.
      expect(
        find.ancestor(
          of: find.byIcon(PhosphorIconsRegular.caretDown),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );
      await tester.tap(find.byIcon(PhosphorIconsRegular.caretDown));
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus?.context?.widget,
        isNot(isA<EditableText>()),
      );
    });
  });
}
