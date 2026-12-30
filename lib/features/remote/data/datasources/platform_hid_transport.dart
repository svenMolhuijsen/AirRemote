import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:air_remote/features/remote/data/datasources/hid_transport.dart';
import 'package:air_remote/features/remote/data/hid/hid_report_encoder.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';

/// Turns input events into HID reports and sends them over Bluetooth.
class PlatformHidTransport implements HidTransport {
  new(this._channel, {this._encoder = const HidReportEncoder()});

  /// Trackpad pixels per wheel step.
  static const scrollStep = 12.0;

  final HidChannel _channel;
  final HidReportEncoder _encoder;

  int _mouseButtons = 0;
  double _restX = 0;
  double _restY = 0;
  double _restWheel = 0;
  double _restHorizontal = 0;

  final Set<GamepadButton> _gamepadButtons = {};
  (double, double) _leftStick = (0, 0);
  (double, double) _rightStick = (0, 0);

  Future<void> _send(Iterable<HidReport> reports) async {
    for (final report in reports) {
      await _channel.sendReport(report.id, report.data);
    }
  }

  @override
  Future<void> movePointer(double dx, double dy) {
    _restX += dx;
    _restY += dy;
    final x = _restX.truncate();
    final y = _restY.truncate();
    if (x == 0 && y == 0) return Future.value();
    _restX -= x;
    _restY -= y;
    return _send(_encoder.mouse(buttons: _mouseButtons, dx: x, dy: y));
  }

  @override
  Future<void> scroll(double dx, double dy) {
    // Content follows the fingers, like a laptop trackpad.
    _restWheel += dy / scrollStep;
    _restHorizontal -= dx / scrollStep;
    final wheel = _restWheel.truncate();
    final horizontal = _restHorizontal.truncate();
    if (wheel == 0 && horizontal == 0) return Future.value();
    _restWheel -= wheel;
    _restHorizontal -= horizontal;
    return _send(
      _encoder.mouse(
        buttons: _mouseButtons,
        wheel: wheel,
        horizontalWheel: horizontal,
      ),
    );
  }

  @override
  Future<void> setPointerButton(PointerButton button, {required bool pressed}) {
    final bit = switch (button) {
      PointerButton.left => 0x01,
      PointerButton.right => 0x02,
    };
    _mouseButtons = pressed ? _mouseButtons | bit : _mouseButtons & ~bit;
    return _send(_encoder.mouse(buttons: _mouseButtons));
  }

  @override
  Future<void> setGamepadButton(GamepadButton button, {required bool pressed}) {
    if (pressed) {
      _gamepadButtons.add(button);
    } else {
      _gamepadButtons.remove(button);
    }
    return _sendGamepad();
  }

  @override
  Future<void> moveStick(GamepadStick stick, double x, double y) {
    switch (stick) {
      case GamepadStick.left:
        _leftStick = (x, y);
      case GamepadStick.right:
        _rightStick = (x, y);
    }
    return _sendGamepad();
  }

  Future<void> _sendGamepad() => _send([
    _encoder.gamepad(
      buttons: _gamepadButtons,
      leftStick: _leftStick,
      rightStick: _rightStick,
    ),
  ]);

  @override
  Future<void> typeText(String text) async {
    for (final rune in text.runes) {
      final stroke = _encoder.strokeFor(String.fromCharCode(rune));
      if (stroke != null) await _send(_encoder.tap(stroke));
    }
  }

  /// How long a media key stays down. Some hosts, macOS among them, miss a
  /// press and release that arrive back to back.
  static const mediaHold = Duration(milliseconds: 40);

  @override
  Future<void> pressMedia(MediaKey key) async {
    await _send([_encoder.consumer(_encoder.mediaUsage(key))]);
    await Future<void>.delayed(mediaHold);
    await _send([_encoder.consumer(0)]);
  }

  @override
  Future<void> pressKey(SpecialKey key, Set<KeyModifier> modifiers) => _send(
    _encoder.tap(
      KeyStroke(_encoder.specialKeyCode(key), _encoder.modifierBits(modifiers)),
    ),
  );

  /// A Bluetooth keyboard and mouse have no apps to open.
  @override
  Future<void> openLink(String link) async {}
}
