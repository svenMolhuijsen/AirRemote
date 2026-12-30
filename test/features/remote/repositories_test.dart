import 'package:air_remote/features/remote/data/datasources/hid_transport.dart';
import 'package:air_remote/features/remote/data/datasources/motion_data_source.dart';
import 'package:air_remote/features/remote/data/repositories/motion_repository_impl.dart';
import 'package:air_remote/features/remote/data/repositories/remote_input_repository_impl.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTransport extends Mock implements HidTransport;

class _MockMotion extends Mock implements MotionDataSource;

void main() {
  setUpAll(() {
    registerFallbackValue(PointerButton.left);
    registerFallbackValue(GamepadButton.a);
    registerFallbackValue(GamepadStick.left);
    registerFallbackValue(SpecialKey.enter);
    registerFallbackValue(MediaKey.mute);
  });

  test('RemoteInputRepositoryImpl forwards every event', () async {
    final transport = _MockTransport();
    when(() => transport.movePointer(any(), any())).thenAnswer((_) async {});
    when(() => transport.scroll(any(), any())).thenAnswer((_) async {});
    when(
      () => transport.setPointerButton(any(), pressed: any(named: 'pressed')),
    ).thenAnswer((_) async {});
    when(
      () => transport.setGamepadButton(any(), pressed: any(named: 'pressed')),
    ).thenAnswer((_) async {});
    when(() => transport.moveStick(any(), any(), any()))
        .thenAnswer((_) async {});
    when(() => transport.typeText(any())).thenAnswer((_) async {});
    when(() => transport.pressMedia(any())).thenAnswer((_) async {});
    when(() => transport.pressKey(any(), any())).thenAnswer((_) async {});
    when(() => transport.openLink(any())).thenAnswer((_) async {});

    final repository = RemoteInputRepositoryImpl(transport);
    await repository.movePointer(1, 2);
    await repository.scroll(3, 4);
    await repository.setPointerButton(PointerButton.right, pressed: true);
    await repository.setGamepadButton(GamepadButton.b, pressed: false);
    await repository.moveStick(GamepadStick.right, 0.1, 0.2);
    await repository.typeText('x');
    await repository.pressMedia(MediaKey.mute);
    await repository.pressKey(SpecialKey.tab, modifiers: {KeyModifier.alt});

    verify(() => transport.movePointer(1, 2)).called(1);
    verify(() => transport.scroll(3, 4)).called(1);
    verify(() => transport.setPointerButton(PointerButton.right, pressed: true))
        .called(1);
    verify(() => transport.setGamepadButton(GamepadButton.b, pressed: false))
        .called(1);
    verify(() => transport.moveStick(GamepadStick.right, 0.1, 0.2)).called(1);
    verify(() => transport.typeText('x')).called(1);
    verify(() => transport.pressMedia(MediaKey.mute)).called(1);
    await repository.openApp(TvApp.youtube);
    verify(() => transport.openLink('https://www.youtube.com')).called(1);
    verify(() => transport.pressKey(SpecialKey.tab, {KeyModifier.alt}))
        .called(1);
  });

  test('MotionRepositoryImpl forwards gyroscope samples', () {
    final dataSource = _MockMotion();
    const sample = GyroSample(x: 1, y: 2, z: 3);
    when(dataSource.gyroscope).thenAnswer((_) => Stream.value(sample));
    expect(MotionRepositoryImpl(dataSource).gyroscope(), emits(sample));
  });
}
