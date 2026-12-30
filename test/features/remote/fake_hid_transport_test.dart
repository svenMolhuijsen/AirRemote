import 'package:air_remote/features/remote/data/datasources/fake_hid_transport.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every event completes without a connection', () async {
    final transport = FakeHidTransport();
    await transport.movePointer(1, 2);
    await transport.scroll(0, 1);
    await transport.setPointerButton(PointerButton.left, pressed: true);
    await transport.setGamepadButton(GamepadButton.a, pressed: true);
    await transport.moveStick(GamepadStick.left, 0.5, 0);
    await transport.typeText('hi');
    await transport.pressMedia(MediaKey.playPause);
    await transport.pressKey(SpecialKey.enter, {KeyModifier.ctrl});
    await transport.openLink('https://www.youtube.com');
  });
}
