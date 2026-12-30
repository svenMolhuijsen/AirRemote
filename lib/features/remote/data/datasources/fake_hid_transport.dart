import 'dart:developer';

import 'package:air_remote/features/remote/data/datasources/hid_transport.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';

/// Logs events instead of sending them, until the HID link exists.
class FakeHidTransport implements HidTransport {
  @override
  Future<void> movePointer(double dx, double dy) async =>
      log('pointer move $dx,$dy');

  @override
  Future<void> scroll(double dx, double dy) async =>
      log('pointer scroll $dx,$dy');

  @override
  Future<void> setPointerButton(
    PointerButton button, {
    required bool pressed,
  }) async => log('pointer ${button.name} pressed=$pressed');

  @override
  Future<void> setGamepadButton(
    GamepadButton button, {
    required bool pressed,
  }) async => log('gamepad ${button.name} pressed=$pressed');

  @override
  Future<void> moveStick(GamepadStick stick, double x, double y) async =>
      log('gamepad ${stick.name} stick $x,$y');

  @override
  Future<void> typeText(String text) async => log('type "$text"');

  @override
  Future<void> pressMedia(MediaKey key) async => log('media ${key.name}');

  @override
  Future<void> pressKey(SpecialKey key, Set<KeyModifier> modifiers) async =>
      log('key ${key.name} + ${modifiers.map((m) => m.name).join('+')}');

  /// A Bluetooth keyboard and mouse have no apps to open.
  @override
  Future<void> openLink(String link) async {}
}
