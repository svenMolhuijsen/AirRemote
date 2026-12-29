import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';

class SendPointerInput {
  const new(this._repository);

  final RemoteInputRepository _repository;

  Future<void> move(double dx, double dy) => _repository.movePointer(dx, dy);

  Future<void> scroll(double dx, double dy) => _repository.scroll(dx, dy);

  Future<void> press(PointerButton button) =>
      _repository.setPointerButton(button, pressed: true);

  Future<void> release(PointerButton button) =>
      _repository.setPointerButton(button, pressed: false);

  Future<void> click(PointerButton button) async {
    await _repository.setPointerButton(button, pressed: true);
    await _repository.setPointerButton(button, pressed: false);
  }
}
