import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/usecases/send_keyboard_input.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockRemoteInputRepository input;
  late KeyboardCubit cubit;

  setUp(() {
    input = MockRemoteInputRepository();
    when(() => input.typeText(any())).thenAnswer((_) async {});
    when(() => input.pressKey(any(), modifiers: any(named: 'modifiers')))
        .thenAnswer((_) async {});
    cubit = KeyboardCubit(sendKeyboardInput: SendKeyboardInput(input));
  });

  setUpAll(() => registerFallbackValue(SpecialKey.enter));

  test('typing appends only the new characters', () {
    cubit.onTextChanged('he', 'hel');
    verify(() => input.typeText('l')).called(1);
  });

  test('deleting sends backspaces', () {
    cubit.onTextChanged('hello', 'he');
    verify(() => input.pressKey(SpecialKey.backspace, modifiers: const {}))
        .called(3);
    verifyNever(() => input.typeText(any()));
  });

  test('replacing text sends backspaces then the new tail', () {
    cubit.onTextChanged('cat', 'cow');
    verify(() => input.pressKey(SpecialKey.backspace, modifiers: const {}))
        .called(2);
    verify(() => input.typeText('ow')).called(1);
  });

  test('modifiers are sticky for one key press', () {
    cubit
      ..toggleModifier(KeyModifier.ctrl)
      ..pressKey(SpecialKey.tab);
    verify(() => input.pressKey(SpecialKey.tab, modifiers: {KeyModifier.ctrl}))
        .called(1);
    expect(cubit.state, isEmpty);
  });

  test('toggling a modifier twice clears it', () {
    cubit
      ..toggleModifier(KeyModifier.alt)
      ..toggleModifier(KeyModifier.alt);
    expect(cubit.state, isEmpty);
  });

  test('a held key repeats until it is let go', () {
    fakeAsync((async) {
      void sent(SpecialKey key, int times) =>
          verify(() => input.pressKey(key, modifiers: any(named: 'modifiers')))
              .called(times);
      cubit.holdKey(SpecialKey.arrowDown);
      sent(SpecialKey.arrowDown, 1);
      async.elapse(KeyboardCubit.repeatDelay);
      sent(SpecialKey.arrowDown, 1);
      async.elapse(KeyboardCubit.repeatInterval * 2);
      sent(SpecialKey.arrowDown, 2);
      cubit.releaseKey();
      async.elapse(KeyboardCubit.repeatInterval * 3);
      verifyNever(
        () => input.pressKey(
          SpecialKey.arrowDown,
          modifiers: any(named: 'modifiers'),
        ),
      );
      // A key still held stops when the cubit closes.
      cubit.holdKey(SpecialKey.arrowUp);
      unawaited(cubit.close());
      async.elapse(KeyboardCubit.repeatDelay * 2);
      sent(SpecialKey.arrowUp, 1);
    });
  });

  test('a held key reports each repeat, not the first press', () {
    fakeAsync((async) {
      var repeats = 0;
      cubit.holdKey(SpecialKey.arrowDown, onRepeat: () => repeats++);
      expect(repeats, 0);
      async.elapse(KeyboardCubit.repeatDelay);
      expect(repeats, 1);
      async.elapse(KeyboardCubit.repeatInterval * 2);
      expect(repeats, 3);
      cubit.releaseKey();
      async.elapse(KeyboardCubit.repeatInterval * 2);
      expect(repeats, 3);
    });
  });
}
