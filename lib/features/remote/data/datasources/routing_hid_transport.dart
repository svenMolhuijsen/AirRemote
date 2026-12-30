import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/remote/data/datasources/hid_transport.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';

/// Sends each input over the link the phone is connected over now:
/// Bluetooth HID reports, or the Wi-Fi remote when [_wifi] is given.
class RoutingHidTransport implements HidTransport {
  const new(this._bluetooth, {required this._active, this._wifi});

  final HidTransport _bluetooth;
  final HidTransport? _wifi;
  final ActiveLink _active;

  HidTransport get _current =>
      _active.value == HostLink.wifi ? _wifi ?? _bluetooth : _bluetooth;

  @override
  Future<void> movePointer(double dx, double dy) =>
      _current.movePointer(dx, dy);

  @override
  Future<void> scroll(double dx, double dy) => _current.scroll(dx, dy);

  @override
  Future<void> setPointerButton(
    PointerButton button, {
    required bool pressed,
  }) => _current.setPointerButton(button, pressed: pressed);

  @override
  Future<void> setGamepadButton(
    GamepadButton button, {
    required bool pressed,
  }) => _current.setGamepadButton(button, pressed: pressed);

  @override
  Future<void> moveStick(GamepadStick stick, double x, double y) =>
      _current.moveStick(stick, x, y);

  @override
  Future<void> typeText(String text) => _current.typeText(text);

  @override
  Future<void> pressMedia(MediaKey key) => _current.pressMedia(key);

  @override
  Future<void> pressKey(SpecialKey key, Set<KeyModifier> modifiers) =>
      _current.pressKey(key, modifiers);

  @override
  Future<void> openLink(String link) => _current.openLink(link);
}
