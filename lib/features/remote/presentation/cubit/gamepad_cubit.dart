import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/usecases/send_gamepad_input.dart';
import 'package:bloc/bloc.dart';

/// State is the set of currently held buttons.
class GamepadCubit extends Cubit<Set<GamepadButton>> {
  new({required SendGamepadInput sendGamepadInput})
    : _send = sendGamepadInput,
      super(const {});

  final SendGamepadInput _send;

  void press(GamepadButton button) {
    emit({...state, button});
    unawaited(_send.button(button, pressed: true));
  }

  void release(GamepadButton button) {
    emit({...state}..remove(button));
    unawaited(_send.button(button, pressed: false));
  }

  /// [x] and [y] are in -1..1.
  void moveStick(GamepadStick stick, double x, double y) =>
      unawaited(_send.stick(stick, x, y));
}
