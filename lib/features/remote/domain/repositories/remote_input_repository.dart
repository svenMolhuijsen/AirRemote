import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';

/// Sends input events to the connected laptop.
abstract interface class RemoteInputRepository {
  Future<void> movePointer(double dx, double dy);

  Future<void> scroll(double dx, double dy);

  Future<void> setPointerButton(PointerButton button, {required bool pressed});

  Future<void> setGamepadButton(GamepadButton button, {required bool pressed});

  Future<void> moveStick(GamepadStick stick, double x, double y);

  Future<void> typeText(String text);

  /// Types one character with the given modifiers held, so a shortcut such
  /// as Ctrl+C reaches the laptop as one key stroke.
  Future<void> typeCharacter(
    String character, {
    Set<KeyModifier> modifiers = const {},
  });

  Future<void> pressKey(SpecialKey key, {Set<KeyModifier> modifiers});
}
