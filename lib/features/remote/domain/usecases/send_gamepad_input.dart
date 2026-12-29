import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';

class SendGamepadInput {
  const new(this._repository);

  final RemoteInputRepository _repository;

  Future<void> button(GamepadButton button, {required bool pressed}) =>
      _repository.setGamepadButton(button, pressed: pressed);

  Future<void> stick(GamepadStick stick, double x, double y) =>
      _repository.moveStick(stick, x, y);
}
