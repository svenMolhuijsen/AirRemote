import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:air_remote/features/remote/domain/entities/pointer_button.dart';
import 'package:air_remote/features/remote/domain/usecases/send_pointer_input.dart';
import 'package:air_remote/features/remote/domain/usecases/watch_gyroscope.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockRemoteInputRepository input;
  late MockMotionRepository motion;
  late StreamController<GyroSample> gyro;

  setUp(() {
    input = MockRemoteInputRepository();
    motion = MockMotionRepository();
    gyro = StreamController<GyroSample>.broadcast();
    when(() => motion.gyroscope()).thenAnswer((_) => gyro.stream);
    when(() => input.movePointer(any(), any())).thenAnswer((_) async {});
    when(() => input.scroll(any(), any())).thenAnswer((_) async {});
    when(() => input.setPointerButton(any(), pressed: any(named: 'pressed')))
        .thenAnswer((_) async {});
  });

  tearDown(() => gyro.close());

  PointerCubit build() => PointerCubit(
    sendPointerInput: SendPointerInput(input),
    watchGyroscope: WatchGyroscope(motion),
  );

  setUpAll(() => registerFallbackValue(PointerButton.left));

  blocTest<PointerCubit, PointerState>(
    'clamps sensitivity between 0.1 and 3.0',
    build: build,
    act: (cubit) => cubit
      ..setSensitivity(5)
      ..setSensitivity(0),
    expect: () => const [
      PointerState(sensitivity: 3),
      PointerState(sensitivity: 0.1),
    ],
  );

  blocTest<PointerCubit, PointerState>(
    'gyro samples move the pointer only while the gyro is active',
    build: build,
    act: (cubit) async {
      await cubit.startGyro();
      gyro.add(const GyroSample(x: 0.5, y: 0, z: 1));
      await Future<void>.delayed(Duration.zero);
      await cubit.stopGyro();
      gyro.add(const GyroSample(x: 1, y: 0, z: 1));
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => const [PointerState(gyroActive: true), PointerState()],
    verify: (_) {
      // sensitivity 0.5 * gain 48 = 24; yaw (z) moves x, pitch (x) moves y.
      verify(() => input.movePointer(-24, -12)).called(1);
      verifyNever(() => input.movePointer(-48, -24));
    },
  );

  blocTest<PointerCubit, PointerState>(
    'a selection holds the left button and lets the gyro move',
    build: build,
    seed: () => const PointerState(gyroActive: true),
    act: (cubit) => cubit
      ..beginSelection()
      ..endSelection()
      ..endSelection(),
    expect: () => const [
      PointerState(gyroActive: true, selecting: true),
      PointerState(gyroActive: true),
    ],
    verify: (_) {
      verify(() => input.setPointerButton(PointerButton.left, pressed: true))
          .called(1);
      verify(() => input.setPointerButton(PointerButton.left, pressed: false))
          .called(1);
    },
  );

  blocTest<PointerCubit, PointerState>(
    'leaving gyro mode lets go of a running selection',
    build: build,
    seed: () => const PointerState(gyroActive: true, selecting: true),
    act: (cubit) => cubit.stopGyro(),
    expect: () => const [PointerState()],
    verify: (_) =>
        verify(() => input.setPointerButton(PointerButton.left, pressed: false))
            .called(1),
  );

  blocTest<PointerCubit, PointerState>(
    'the gyro only runs while the mouse is on screen',
    build: build,
    act: (cubit) async {
      // Switched on while the mouse is away: it waits.
      await cubit.setGyroEnabled(enabled: true);
      await cubit.show();
      // Switched on again while running: nothing changes.
      await cubit.setGyroEnabled(enabled: true);
      await cubit.setGyroEnabled(enabled: false);
      await cubit.setGyroEnabled(enabled: true);
      await cubit.hide();
      // Shown with the gyro off: it stays off.
      await cubit.setGyroEnabled(enabled: false);
      await cubit.show();
    },
    expect: () => const [
      // The first emit always goes out, even when nothing changed.
      PointerState(),
      PointerState(gyroActive: true),
      PointerState(gyroActive: true, gyroEnabled: false),
      PointerState(gyroEnabled: false),
      PointerState(),
      PointerState(gyroActive: true),
      PointerState(),
      PointerState(gyroEnabled: false),
    ],
  );

  test('click presses and releases the button', () async {
    build().click(PointerButton.right);
    await Future<void>.delayed(Duration.zero);
    verifyInOrder([
      () => input.setPointerButton(PointerButton.right, pressed: true),
      () => input.setPointerButton(PointerButton.right, pressed: false),
    ]);
  });

  test('dragBy scales the movement by sensitivity', () async {
    // trackpadGain 3 * sensitivity 0.5 * 2 = 3.
    build().dragBy(2, -1);
    await Future<void>.delayed(Duration.zero);
    verify(() => input.movePointer(6, -3)).called(1);
  });

  test('scrollBy forwards the delta', () async {
    build().scrollBy(1, 2);
    await Future<void>.delayed(Duration.zero);
    verify(() => input.scroll(1, 2)).called(1);
  });

  blocTest<PointerCubit, PointerState>(
    'a pause stops the gyro for now and ends with the mouse screen',
    build: build,
    act: (cubit) async {
      await cubit.show();
      await cubit.setGyroPaused(paused: true);
      // Switching the setting on again keeps the pause.
      await cubit.setGyroEnabled(enabled: true);
      await cubit.setGyroPaused(paused: false);
      await cubit.setGyroPaused(paused: true);
      await cubit.hide();
      // Back on screen: running again.
      await cubit.show();
      // The setting off ends a pause as well.
      await cubit.setGyroPaused(paused: true);
      await cubit.setGyroEnabled(enabled: false);
    },
    expect: () => const [
      PointerState(gyroActive: true),
      PointerState(gyroActive: true, gyroPaused: true),
      PointerState(gyroPaused: true),
      PointerState(),
      PointerState(gyroActive: true),
      PointerState(gyroActive: true, gyroPaused: true),
      PointerState(gyroPaused: true),
      PointerState(),
      PointerState(gyroActive: true),
      PointerState(gyroActive: true, gyroPaused: true),
      PointerState(gyroPaused: true),
      PointerState(gyroEnabled: false),
    ],
  );

  blocTest<PointerCubit, PointerState>(
    'takes over the mouse settings',
    build: build,
    act: (cubit) => cubit.applySettings(sensitivity: 2, gyroEnabled: false),
    expect: () => const [
      PointerState(sensitivity: 2),
      PointerState(sensitivity: 2, gyroEnabled: false),
    ],
  );
}
