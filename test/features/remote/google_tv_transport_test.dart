import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/data/datasources/google_tv_transport.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLink extends Mock implements GoogleTvLink;

void main() {
  late _MockLink link;
  late GoogleTvTransport transport;

  setUp(() {
    link = _MockLink();
    transport = GoogleTvTransport(link);
  });

  test('every key and media key has an Android key code', () async {
    for (final key in SpecialKey.values) {
      await transport.pressKey(key, const {});
    }
    for (final key in MediaKey.values) {
      await transport.pressMedia(key);
    }
    verify(() => link.press(any()))
        .called(SpecialKey.values.length + MediaKey.values.length);
    expect(GoogleTvTransport.keys[SpecialKey.arrowUp], 19);
    expect(GoogleTvTransport.media[MediaKey.power], 26);
  });

  test('the D-pad and A and B steer the TV; the rest is silent', () async {
    await transport.setGamepadButton(GamepadButton.a, pressed: true);
    await transport.setGamepadButton(GamepadButton.a, pressed: false);
    await transport.setGamepadButton(GamepadButton.x, pressed: true);
    verify(() => link.press(23)).called(1);
    verifyNever(() => link.press(any(that: isNot(23))));

    await transport.movePointer(1, 1);
    await transport.scroll(0, 1);
    await transport.setPointerButton(PointerButton.left, pressed: true);
    await transport.moveStick(GamepadStick.left, 1, 0);
    verifyNoMoreInteractions(link);
  });

  test('text goes to the TV field', () async {
    await transport.typeText('hello');
    verify(() => link.type('hello')).called(1);
  });

  test('links open apps on the TV', () async {
    await transport.openLink('https://www.youtube.com');
    verify(() => link.openLink('https://www.youtube.com')).called(1);
  });
}
