import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';

class SendKeyboardInput {
  const new(this._repository);

  final RemoteInputRepository _repository;

  Future<void> text(String text) => _repository.typeText(text);

  Future<void> character(
    String character, {
    Set<KeyModifier> modifiers = const {},
  }) => _repository.typeCharacter(character, modifiers: modifiers);

  Future<void> key(SpecialKey key, {Set<KeyModifier> modifiers = const {}}) =>
      _repository.pressKey(key, modifiers: modifiers);
}
