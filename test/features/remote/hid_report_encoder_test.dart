import 'package:air_remote/features/remote/data/hid/hid_report_encoder.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const encoder = HidReportEncoder();

  group('mouse', () {
    test('writes buttons, movement and wheels as signed bytes', () {
      final [report] = encoder.mouse(
        buttons: 0x01,
        dx: -1,
        dy: 5,
        wheel: -2,
        horizontalWheel: 3,
      );
      expect(report.id, HidReportEncoder.mouseId);
      expect(report.data, [0x01, 0xFF, 0x05, 0xFE, 0x03]);
    });

    test('splits movement larger than 127 into several reports', () {
      final reports = encoder.mouse(buttons: 0, dx: 300, dy: -130);
      expect(reports.map((r) => r.data[1]), [127, 127, 46]);
      expect(reports.map((r) => r.data[2]), [0x81, 0xFD, 0]);
    });

    test('a report without movement still carries the buttons', () {
      expect(encoder.mouse(buttons: 0x02).single.data, [2, 0, 0, 0, 0]);
    });
  });

  group('keyboard', () {
    final strokes = <String, (int, int)>{
      'a': (0x04, 0),
      'z': (0x1D, 0),
      'A': (0x04, HidReportEncoder.leftShift),
      '1': (0x1E, 0),
      '0': (0x27, 0),
      ' ': (0x2C, 0),
      '!': (0x1E, HidReportEncoder.leftShift),
      '?': (0x38, HidReportEncoder.leftShift),
      '\n': (0x28, 0),
    };
    for (final MapEntry(key: char, value: (code, modifiers))
        in strokes.entries) {
      test('types ${char.codeUnitAt(0)} as $code', () {
        final stroke = encoder.strokeFor(char)!;
        expect(stroke.keyCode, code);
        expect(stroke.modifiers, modifiers);
      });
    }

    test('characters without a US key are skipped', () {
      expect(encoder.strokeFor('é'), isNull);
    });

    test('a tap is a press followed by a release', () {
      final [press, release] = encoder.tap(const KeyStroke(0x04, 0x02));
      expect(press.id, HidReportEncoder.keyboardId);
      expect(press.data, [0x02, 0, 0x04, 0, 0, 0, 0, 0]);
      expect(release.data, List.filled(8, 0));
    });

    test('maps modifiers to bits', () {
      expect(encoder.modifierBits(KeyModifier.values.toSet()), 0x0F);
      expect(encoder.modifierBits({}), 0);
    });

    test('maps special keys', () {
      expect(SpecialKey.values.map(encoder.specialKeyCode), [
        0x29, // escape
        0x2B, // tab
        0x28, // enter
        0x2A, // backspace
        0x52, // up
        0x51, // down
        0x50, // left
        0x4F, // right
        for (var code = 0x3A; code <= 0x45; code++) code, // F1 to F12
      ]);
    });
  });

  group('consumer', () {
    test('home fits the 10-bit usage range of the descriptor', () {
      final report = encoder.consumer(encoder.mediaUsage(MediaKey.home));
      expect(report.data, [0x23, 0x02]);
    });

    test('writes the usage as two bytes, low first', () {
      final report = encoder.consumer(0x1E9);
      expect(report.id, HidReportEncoder.consumerId);
      expect(report.data, [0xE9, 0x01]);
    });

    test('maps media keys to consumer usages', () {
      expect(MediaKey.values.map(encoder.mediaUsage), [
        0xCD, // play/pause
        0xB5, // next
        0xB6, // previous
        0xE9, // volume up
        0xEA, // volume down
        0xE2, // mute
        0x223, // home
        0xB3, // fast forward
        0xB4, // rewind
        0x30, // power
        0x9C, // channel up
        0x9D, // channel down
        0x89, // input
        0x60, // info
        0x8D, // guide
        0x19F, // settings
        0x221, // search
      ]);
    });
  });

  group('gamepad', () {
    test('writes buttons, axes and a centred hat', () {
      final report = encoder.gamepad(
        buttons: {GamepadButton.a, GamepadButton.start},
        leftStick: (1, -1),
        rightStick: (0.5, 2),
      );
      expect(report.id, HidReportEncoder.gamepadId);
      expect(report.data, [0x81, 0, 127, 0x81, 64, 127, 8]);
    });

    final hats = <Set<GamepadButton>, int>{
      {GamepadButton.dpadUp}: 0,
      {GamepadButton.dpadUp, GamepadButton.dpadRight}: 1,
      {GamepadButton.dpadRight}: 2,
      {GamepadButton.dpadDown, GamepadButton.dpadRight}: 3,
      {GamepadButton.dpadDown}: 4,
      {GamepadButton.dpadDown, GamepadButton.dpadLeft}: 5,
      {GamepadButton.dpadLeft}: 6,
      {GamepadButton.dpadUp, GamepadButton.dpadLeft}: 7,
      {GamepadButton.dpadUp, GamepadButton.dpadDown}: 8,
    };
    for (final MapEntry(key: held, value: hat) in hats.entries) {
      test('hat for ${held.map((b) => b.name).join('+')} is $hat', () {
        expect(encoder.gamepad(buttons: held).data[6], hat);
      });
    }
  });
}
