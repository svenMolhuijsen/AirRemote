import 'dart:typed_data';

import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';

/// One HID input report: the report id from the descriptor and its bytes.
class HidReport {
  const new(this.id, this.data);

  final int id;
  final Uint8List data;
}

/// A key code plus the modifier bits needed to type one character.
class KeyStroke {
  const new(this.keyCode, [this.modifiers = 0]);

  final int keyCode;
  final int modifiers;
}

/// Builds reports in the layout of `HidDescriptor.kt`. Pure, so it is tested
/// without a device.
class HidReportEncoder {
  const new();

  static const keyboardId = 1;
  static const mouseId = 2;
  static const gamepadId = 3;
  static const consumerId = 4;

  static const leftShift = 0x02;
  static const _maxDelta = 127;

  // ---------------------------------------------------------------- mouse

  /// Splits a movement into reports of at most 127 counts per axis.
  List<HidReport> mouse({
    required int buttons,
    int dx = 0,
    int dy = 0,
    int wheel = 0,
    int horizontalWheel = 0,
  }) {
    final reports = <HidReport>[];
    var restX = dx;
    var restY = dy;
    var restWheel = wheel;
    var restHorizontal = horizontalWheel;
    do {
      final x = restX.clamp(-_maxDelta, _maxDelta);
      final y = restY.clamp(-_maxDelta, _maxDelta);
      final w = restWheel.clamp(-_maxDelta, _maxDelta);
      final h = restHorizontal.clamp(-_maxDelta, _maxDelta);
      reports.add(
        HidReport(
          mouseId,
          Uint8List.fromList([
            buttons & 0x07,
            x & 0xFF,
            y & 0xFF,
            w & 0xFF,
            h & 0xFF,
          ]),
        ),
      );
      restX -= x;
      restY -= y;
      restWheel -= w;
      restHorizontal -= h;
    } while (restX != 0 || restY != 0 || restWheel != 0 || restHorizontal != 0);
    return reports;
  }

  // ------------------------------------------------------------- keyboard

  HidReport keyboard({int modifiers = 0, int keyCode = 0}) => HidReport(
    keyboardId,
    Uint8List.fromList([modifiers & 0xFF, 0, keyCode & 0xFF, 0, 0, 0, 0, 0]),
  );

  /// A press and a release, so the laptop sees one key stroke.
  List<HidReport> tap(KeyStroke stroke) => [
    keyboard(modifiers: stroke.modifiers, keyCode: stroke.keyCode),
    keyboard(),
  ];

  int modifierBits(Set<KeyModifier> modifiers) {
    var bits = 0;
    for (final modifier in modifiers) {
      bits |= switch (modifier) {
        KeyModifier.ctrl => 0x01,
        KeyModifier.shift => 0x02,
        KeyModifier.alt => 0x04,
        KeyModifier.meta => 0x08,
      };
    }
    return bits;
  }

  int specialKeyCode(SpecialKey key) => switch (key) {
    SpecialKey.enter => 0x28,
    SpecialKey.escape => 0x29,
    SpecialKey.backspace => 0x2A,
    SpecialKey.tab => 0x2B,
    SpecialKey.arrowRight => 0x4F,
    SpecialKey.arrowLeft => 0x50,
    SpecialKey.arrowDown => 0x51,
    SpecialKey.arrowUp => 0x52,
    // F1 to F12 are consecutive usage codes from 0x3A.
    SpecialKey.f1 ||
    SpecialKey.f2 ||
    SpecialKey.f3 ||
    SpecialKey.f4 ||
    SpecialKey.f5 ||
    SpecialKey.f6 ||
    SpecialKey.f7 ||
    SpecialKey.f8 ||
    SpecialKey.f9 ||
    SpecialKey.f10 ||
    SpecialKey.f11 ||
    SpecialKey.f12 => 0x3A + key.index - SpecialKey.f1.index,
  };

  /// Maps a character to a key stroke on a US layout, or null when the
  /// character has no key there.
  KeyStroke? strokeFor(String char) {
    final code = char.codeUnitAt(0);
    if (code >= 0x61 && code <= 0x7A) return KeyStroke(0x04 + code - 0x61);
    if (code >= 0x41 && code <= 0x5A) {
      return KeyStroke(0x04 + code - 0x41, leftShift);
    }
    if (code >= 0x31 && code <= 0x39) return KeyStroke(0x1E + code - 0x31);
    return _symbols[char];
  }

  static const _symbols = <String, KeyStroke>{
    '0': KeyStroke(0x27),
    '\n': KeyStroke(0x28),
    '\t': KeyStroke(0x2B),
    ' ': KeyStroke(0x2C),
    '-': KeyStroke(0x2D),
    '=': KeyStroke(0x2E),
    '[': KeyStroke(0x2F),
    ']': KeyStroke(0x30),
    r'\': KeyStroke(0x31),
    ';': KeyStroke(0x33),
    "'": KeyStroke(0x34),
    '`': KeyStroke(0x35),
    ',': KeyStroke(0x36),
    '.': KeyStroke(0x37),
    '/': KeyStroke(0x38),
    '!': KeyStroke(0x1E, leftShift),
    '@': KeyStroke(0x1F, leftShift),
    '#': KeyStroke(0x20, leftShift),
    r'$': KeyStroke(0x21, leftShift),
    '%': KeyStroke(0x22, leftShift),
    '^': KeyStroke(0x23, leftShift),
    '&': KeyStroke(0x24, leftShift),
    '*': KeyStroke(0x25, leftShift),
    '(': KeyStroke(0x26, leftShift),
    ')': KeyStroke(0x27, leftShift),
    '_': KeyStroke(0x2D, leftShift),
    '+': KeyStroke(0x2E, leftShift),
    '{': KeyStroke(0x2F, leftShift),
    '}': KeyStroke(0x30, leftShift),
    '|': KeyStroke(0x31, leftShift),
    ':': KeyStroke(0x33, leftShift),
    '"': KeyStroke(0x34, leftShift),
    '~': KeyStroke(0x35, leftShift),
    '<': KeyStroke(0x36, leftShift),
    '>': KeyStroke(0x37, leftShift),
    '?': KeyStroke(0x38, leftShift),
  };

  // -------------------------------------------------------------- gamepad

  /// [leftStick] and [rightStick] hold x and y in -1..1.
  HidReport gamepad({
    required Set<GamepadButton> buttons,
    (double, double) leftStick = (0, 0),
    (double, double) rightStick = (0, 0),
  }) {
    var bits = 0;
    for (final button in buttons) {
      final bit = _buttonBits[button];
      if (bit != null) bits |= 1 << bit;
    }
    int axis(double value) => (value.clamp(-1.0, 1.0) * 127).round() & 0xFF;
    return HidReport(
      gamepadId,
      Uint8List.fromList([
        bits & 0xFF,
        (bits >> 8) & 0xFF,
        axis(leftStick.$1),
        axis(leftStick.$2),
        axis(rightStick.$1),
        axis(rightStick.$2),
        _hat(buttons),
      ]),
    );
  }

  static const _buttonBits = <GamepadButton, int>{
    GamepadButton.a: 0,
    GamepadButton.b: 1,
    GamepadButton.x: 2,
    GamepadButton.y: 3,
    GamepadButton.l1: 4,
    GamepadButton.r1: 5,
    GamepadButton.select: 6,
    GamepadButton.start: 7,
  };

  /// Hat switch: 0 is up, clockwise in steps of 45 degrees, 8 is centred.
  int _hat(Set<GamepadButton> buttons) {
    final up = buttons.contains(GamepadButton.dpadUp);
    final down = buttons.contains(GamepadButton.dpadDown);
    final left = buttons.contains(GamepadButton.dpadLeft);
    final right = buttons.contains(GamepadButton.dpadRight);
    final vertical = up == down ? 0 : (up ? -1 : 1);
    final horizontal = left == right ? 0 : (left ? -1 : 1);
    return switch ((vertical, horizontal)) {
      (-1, 0) => 0,
      (-1, 1) => 1,
      (0, 1) => 2,
      (1, 1) => 3,
      (1, 0) => 4,
      (1, -1) => 5,
      (0, -1) => 6,
      (-1, -1) => 7,
      _ => 8,
    };
  }

  // ------------------------------------------------------------- consumer

  /// One consumer control report: a 16-bit usage, 0 for none pressed.
  HidReport consumer(int usage) => HidReport(
    consumerId,
    Uint8List.fromList([usage & 0xFF, (usage >> 8) & 0xFF]),
  );

  /// The consumer page usage of a media key.
  int mediaUsage(MediaKey key) => switch (key) {
    MediaKey.playPause => 0xCD,
    MediaKey.next => 0xB5,
    MediaKey.previous => 0xB6,
    MediaKey.volumeUp => 0xE9,
    MediaKey.volumeDown => 0xEA,
    MediaKey.mute => 0xE2,
    // AC Home: the Home key of a TV, on Android TV and Google TV.
    MediaKey.home => 0x223,
    // Consumer Power: Android TV and boxes switch off or sleep, Windows
    // and macOS sleep or ask what to do.
    MediaKey.power => 0x30,
    // Channel Increment and Decrement: TVs and boxes; computers ignore them.
    MediaKey.channelUp => 0x9C,
    MediaKey.channelDown => 0x9D,
    // TV menu keys: best effort over Bluetooth, where most hosts have no
    // such menus. Over Wi-Fi a Google TV gets its own key codes.
    MediaKey.input => 0x89, // Media Select TV
    MediaKey.info => 0x60, // Data On Screen
    MediaKey.guide => 0x8D, // Media Select Program Guide
    MediaKey.settings => 0x19F, // AL Control Panel
    MediaKey.search => 0x221, // AC Search
    MediaKey.fastForward => 0xB3,
    MediaKey.rewind => 0xB4,
  };
}
