import 'package:air_remote/features/remote/data/datasources/sensors_motion_data_source.dart';
import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sensors_plus_platform_interface/sensors_plus_platform_interface.dart';

class _MockSensors extends Mock
    with MockPlatformInterfaceMixin
    implements SensorsPlatform;

void main() {
  setUpAll(() => registerFallbackValue(Duration.zero));

  test('maps gyroscope events to samples', () {
    final platform = _MockSensors();
    SensorsPlatform.instance = platform;
    when(
      () => platform.gyroscopeEventStream(
        samplingPeriod: any(named: 'samplingPeriod'),
      ),
    ).thenAnswer((_) => Stream.value(GyroscopeEvent(1, 2, 3, DateTime(2026))));

    expect(
      SensorsMotionDataSource().gyroscope(),
      emits(const GyroSample(x: 1, y: 2, z: 3)),
    );
  });
}
