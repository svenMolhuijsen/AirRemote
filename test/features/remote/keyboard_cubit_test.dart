import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/usecases/send_keyboard_input.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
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

  test('a character takes the sticky modifiers, which then clear', () {
    when(() => input.typeCharacter(any(), modifiers: any(named: 'modifiers')))
        .thenAnswer((_) async {});
    cubit
      ..toggleModifier(KeyModifier.ctrl)
      ..typeCharacter('c');
    verify(() => input.typeCharacter('c', modifiers: {KeyModifier.ctrl}))
        .called(1);
    expect(cubit.state, isEmpty);
  });

  test('toggling a modifier twice clears it', () {
    cubit
      ..toggleModifier(KeyModifier.alt)
      ..toggleModifier(KeyModifier.alt);
    expect(cubit.state, isEmpty);
  });
}
