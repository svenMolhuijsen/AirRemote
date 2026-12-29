import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/usecases/send_gamepad_input.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockRemoteInputRepository input;

  setUpAll(() {
    registerFallbackValue(GamepadButton.a);
    registerFallbackValue(GamepadStick.left);
  });

  setUp(() {
    input = MockRemoteInputRepository();
    when(() => input.setGamepadButton(any(), pressed: any(named: 'pressed')))
        .thenAnswer((_) async {});
    when(() => input.moveStick(any(), any(), any())).thenAnswer((_) async {});
  });

  GamepadCubit build() =>
      GamepadCubit(sendGamepadInput: SendGamepadInput(input));

  blocTest<GamepadCubit, Set<GamepadButton>>(
    'tracks held buttons and reports presses and releases',
    build: build,
    act: (cubit) => cubit
      ..press(GamepadButton.a)
      ..press(GamepadButton.b)
      ..release(GamepadButton.a),
    expect: () => [
      {GamepadButton.a},
      {GamepadButton.a, GamepadButton.b},
      {GamepadButton.b},
    ],
    verify: (_) {
      verify(() => input.setGamepadButton(GamepadButton.a, pressed: true))
          .called(1);
      verify(() => input.setGamepadButton(GamepadButton.a, pressed: false))
          .called(1);
    },
  );

  test('moveStick forwards the axes', () {
    build().moveStick(GamepadStick.right, 0.5, -1);
    verify(() => input.moveStick(GamepadStick.right, 0.5, -1)).called(1);
  });
}
