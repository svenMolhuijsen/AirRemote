import 'package:air_remote/features/remote/data/datasources/hid_transport.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';

class RemoteInputRepositoryImpl implements RemoteInputRepository {
  const new(this._transport);

  final HidTransport _transport;

  @override
  Future<void> movePointer(double dx, double dy) =>
      _transport.movePointer(dx, dy);

  @override
  Future<void> scroll(double dx, double dy) => _transport.scroll(dx, dy);

  @override
  Future<void> setPointerButton(
    PointerButton button, {
    required bool pressed,
  }) => _transport.setPointerButton(button, pressed: pressed);

  @override
  Future<void> setGamepadButton(
    GamepadButton button, {
    required bool pressed,
  }) => _transport.setGamepadButton(button, pressed: pressed);

  @override
  Future<void> moveStick(GamepadStick stick, double x, double y) =>
      _transport.moveStick(stick, x, y);

  @override
  Future<void> typeText(String text) => _transport.typeText(text);

  @override
  Future<void> pressMedia(MediaKey key) => _transport.pressMedia(key);

  @override
  Future<void> pressKey(
    SpecialKey key, {
    Set<KeyModifier> modifiers = const {},
  }) => _transport.pressKey(key, modifiers);

  @override
  Future<void> openApp(TvApp app) => _transport.openLink(app.link);
}
