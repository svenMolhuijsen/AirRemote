import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/data/datasources/hid_transport.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';

/// Sends input to a Google TV as Android key presses and text.
///
/// The TV's remote service has no pointer: mouse movement, scrolling and
/// mouse buttons do nothing. The gamepad's D-pad and A and B buttons work
/// as the arrows, OK and Back.
class GoogleTvTransport implements HidTransport {
  const new(this._link);

  final GoogleTvLink _link;

  /// Android key codes (`KeyEvent.KEYCODE_*`).
  static const Map<SpecialKey, int> keys = {
    SpecialKey.escape: 4, // Back
    SpecialKey.tab: 61,
    SpecialKey.enter: 66,
    SpecialKey.backspace: 67,
    SpecialKey.arrowUp: 19,
    SpecialKey.arrowDown: 20,
    SpecialKey.arrowLeft: 21,
    SpecialKey.arrowRight: 22,
    SpecialKey.f1: 131,
    SpecialKey.f2: 132,
    SpecialKey.f3: 133,
    SpecialKey.f4: 134,
    SpecialKey.f5: 135,
    SpecialKey.f6: 136,
    SpecialKey.f7: 137,
    SpecialKey.f8: 138,
    SpecialKey.f9: 139,
    SpecialKey.f10: 140,
    SpecialKey.f11: 141,
    SpecialKey.f12: 142,
  };

  static const Map<MediaKey, int> media = {
    MediaKey.playPause: 85,
    MediaKey.next: 87,
    MediaKey.previous: 88,
    MediaKey.volumeUp: 24,
    MediaKey.volumeDown: 25,
    MediaKey.mute: 164,
    MediaKey.home: 3,
    MediaKey.fastForward: 90,
    MediaKey.rewind: 89,
    MediaKey.power: 26,
    MediaKey.channelUp: 166,
    MediaKey.channelDown: 167,
    MediaKey.input: 178,
    MediaKey.info: 165,
    MediaKey.guide: 172,
    MediaKey.settings: 176,
    MediaKey.search: 84,
  };

  static const Map<GamepadButton, int> gamepad = {
    GamepadButton.dpadUp: 19,
    GamepadButton.dpadDown: 20,
    GamepadButton.dpadLeft: 21,
    GamepadButton.dpadRight: 22,
    GamepadButton.a: 23, // D-pad centre: OK
    GamepadButton.b: 4, // Back
  };

  @override
  Future<void> movePointer(double dx, double dy) async {}

  @override
  Future<void> scroll(double dx, double dy) async {}

  @override
  Future<void> setPointerButton(
    PointerButton button, {
    required bool pressed,
  }) async {}

  @override
  Future<void> setGamepadButton(
    GamepadButton button, {
    required bool pressed,
  }) async {
    final code = gamepad[button];
    if (pressed && code != null) _link.press(code);
  }

  @override
  Future<void> moveStick(GamepadStick stick, double x, double y) async {}

  @override
  Future<void> typeText(String text) async => _link.type(text);

  @override
  Future<void> pressMedia(MediaKey key) async => _link.press(media[key]!);

  @override
  Future<void> pressKey(SpecialKey key, Set<KeyModifier> modifiers) async =>
      _link.press(keys[key]!);

  @override
  Future<void> openLink(String link) async => _link.openLink(link);
}
