import 'dart:typed_data';

import 'package:air_remote/features/remote/data/datasources/platform_hid_transport.dart';
import 'package:air_remote/features/remote/data/hid/hid_report_encoder.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockHidChannel channel;
  late PlatformHidTransport transport;
  late List<(int, List<int>)> sent;

  setUpAll(() => registerFallbackValue(Uint8List(0)));

  setUp(() {
    channel = MockHidChannel();
    transport = PlatformHidTransport(channel);
    sent = [];
    when(() => channel.sendReport(any(), any())).thenAnswer((call) async {
      sent.add((
        call.positionalArguments[0] as int,
        (call.positionalArguments[1] as Uint8List).toList(),
      ));
      return true;
    });
  });

  test('keeps fractional pointer movement for the next event', () async {
    await transport.movePointer(0.6, 0);
    expect(sent, isEmpty);
    await transport.movePointer(0.6, -2.5);
    expect(sent.single.$1, HidReportEncoder.mouseId);
    expect(sent.single.$2, [0, 1, 0xFE, 0, 0]);
  });

  test('scrolls in wheel steps', () async {
    await transport.scroll(0, 6);
    expect(sent, isEmpty);
    await transport.scroll(-12, 6);
    expect(sent.single.$2, [0, 0, 0, 1, 1]);
  });

  test('holds buttons across movement', () async {
    await transport.setPointerButton(PointerButton.left, pressed: true);
    await transport.setPointerButton(PointerButton.right, pressed: true);
    await transport.movePointer(1, 0);
    await transport.setPointerButton(PointerButton.left, pressed: false);
    expect(sent.map((r) => r.$2.first), [1, 3, 3, 2]);
  });

  test('sends the full gamepad state on every change', () async {
    await transport.setGamepadButton(GamepadButton.b, pressed: true);
    await transport.moveStick(GamepadStick.left, 1, 0);
    await transport.moveStick(GamepadStick.right, 0, -1);
    await transport.setGamepadButton(GamepadButton.b, pressed: false);
    expect(sent.map((r) => r.$1).toSet(), {HidReportEncoder.gamepadId});
    expect(sent.last.$2, [0, 0, 127, 0, 0, 0x81, 8]);
  });

  test('types known characters as taps', () async {
    await transport.typeText('Hé');
    // H is one tap (press + release); é has no key and is skipped.
    expect(sent.map((r) => r.$2.sublist(0, 3)), [
      [0x02, 0, 0x0B],
      [0, 0, 0],
    ]);
  });

  test('a media key is held briefly, then released', () async {
    final watch = Stopwatch()..start();
    await transport.pressMedia(MediaKey.volumeUp);
    expect(watch.elapsed, greaterThanOrEqualTo(PlatformHidTransport.mediaHold));
    expect(sent.map((r) => r.$1), [
      HidReportEncoder.consumerId,
      HidReportEncoder.consumerId,
    ]);
    expect(sent.map((r) => r.$2), [
      [0xE9, 0],
      [0, 0],
    ]);
  });

  test('presses special keys with modifiers', () async {
    await transport.pressKey(SpecialKey.tab, {KeyModifier.alt});
    expect(sent.first.$2.sublist(0, 3), [0x04, 0, 0x2B]);
  });

  test('a Bluetooth host has no apps: links send nothing', () async {
    await transport.openLink('https://www.youtube.com');
    verifyNever(() => channel.sendReport(any(), any()));
  });
}
