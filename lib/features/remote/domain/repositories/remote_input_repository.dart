import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/entities/tv_app.dart';

/// Sends input events to the connected laptop.
abstract interface class RemoteInputRepository {
  Future<void> movePointer(double dx, double dy);

  Future<void> scroll(double dx, double dy);

  Future<void> setPointerButton(PointerButton button, {required bool pressed});

  Future<void> setGamepadButton(GamepadButton button, {required bool pressed});

  Future<void> moveStick(GamepadStick stick, double x, double y);

  Future<void> typeText(String text);

  /// Presses and releases a media key such as play or volume up.
  Future<void> pressMedia(MediaKey key);

  Future<void> pressKey(SpecialKey key, {Set<KeyModifier> modifiers});

  /// Opens [app] on the TV. Hosts without apps ignore it.
  Future<void> openApp(TvApp app);
}
