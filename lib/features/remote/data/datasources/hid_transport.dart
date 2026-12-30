import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';

/// Boundary to a host's input: Bluetooth HID reports (mouse, gamepad and
/// keyboard), or a Google TV's remote keys over Wi-Fi.
abstract interface class HidTransport {
  Future<void> movePointer(double dx, double dy);

  Future<void> scroll(double dx, double dy);

  Future<void> setPointerButton(PointerButton button, {required bool pressed});

  Future<void> setGamepadButton(GamepadButton button, {required bool pressed});

  Future<void> moveStick(GamepadStick stick, double x, double y);

  Future<void> typeText(String text);

  Future<void> pressMedia(MediaKey key);

  Future<void> pressKey(SpecialKey key, Set<KeyModifier> modifiers);

  /// Opens [link] on hosts that have apps; others ignore it.
  Future<void> openLink(String link);
}
