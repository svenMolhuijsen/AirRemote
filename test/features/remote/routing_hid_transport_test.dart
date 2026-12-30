import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/remote/data/datasources/hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/routing_hid_transport.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTransport extends Mock implements HidTransport;

void main() {
  late _MockTransport bluetooth;
  late _MockTransport wifi;
  late ActiveLink active;

  setUpAll(() {
    registerFallbackValue(PointerButton.left);
    registerFallbackValue(GamepadButton.a);
    registerFallbackValue(GamepadStick.left);
    registerFallbackValue(MediaKey.home);
    registerFallbackValue(SpecialKey.enter);
  });

  _MockTransport stub() {
    final t = _MockTransport();
    when(() => t.movePointer(any(), any())).thenAnswer((_) async {});
    when(() => t.scroll(any(), any())).thenAnswer((_) async {});
    when(() => t.setPointerButton(any(), pressed: any(named: 'pressed')))
        .thenAnswer((_) async {});
    when(() => t.setGamepadButton(any(), pressed: any(named: 'pressed')))
        .thenAnswer((_) async {});
    when(() => t.moveStick(any(), any(), any())).thenAnswer((_) async {});
    when(() => t.typeText(any())).thenAnswer((_) async {});
    when(() => t.pressMedia(any())).thenAnswer((_) async {});
    when(() => t.pressKey(any(), any())).thenAnswer((_) async {});
    when(() => t.openLink(any())).thenAnswer((_) async {});
    return t;
  }

  setUp(() {
    bluetooth = stub();
    wifi = stub();
    active = ActiveLink();
  });

  Future<void> sendAll(HidTransport t) async {
    await t.movePointer(1, 2);
    await t.scroll(0, 3);
    await t.setPointerButton(PointerButton.left, pressed: true);
    await t.setGamepadButton(GamepadButton.a, pressed: true);
    await t.moveStick(GamepadStick.left, .5, 0);
    await t.typeText('hi');
    await t.pressMedia(MediaKey.home);
    await t.pressKey(SpecialKey.enter, const {});
    await t.openLink('l');
  }

  void verifyAll(_MockTransport t) {
    verify(() => t.movePointer(1, 2)).called(1);
    verify(() => t.scroll(0, 3)).called(1);
    verify(() => t.setPointerButton(PointerButton.left, pressed: true))
        .called(1);
    verify(() => t.setGamepadButton(GamepadButton.a, pressed: true)).called(1);
    verify(() => t.moveStick(GamepadStick.left, .5, 0)).called(1);
    verify(() => t.typeText('hi')).called(1);
    verify(() => t.pressMedia(MediaKey.home)).called(1);
    verify(() => t.pressKey(SpecialKey.enter, const {})).called(1);
    verify(() => t.openLink('l')).called(1);
  }

  test('Bluetooth unless the connection is over Wi-Fi', () async {
    await sendAll(RoutingHidTransport(bluetooth, active: active, wifi: wifi));
    verifyAll(bluetooth);
    verifyZeroInteractions(wifi);
  });

  test('Wi-Fi while the connection is over Wi-Fi', () async {
    active.value = HostLink.wifi;
    await sendAll(RoutingHidTransport(bluetooth, active: active, wifi: wifi));
    verifyAll(wifi);
    verifyZeroInteractions(bluetooth);
  });

  test('without a Wi-Fi side everything goes over Bluetooth', () async {
    active.value = HostLink.wifi;
    await sendAll(RoutingHidTransport(bluetooth, active: active));
    verifyAll(bluetooth);
  });
}
