import 'package:air_remote/features/remote/data/datasources/motion_data_source.dart';
import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Reads the phone gyroscope through `sensors_plus`.
class SensorsMotionDataSource implements MotionDataSource {
  @override
  Stream<GyroSample> gyroscope() {
    return gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval)
        .map((e) => GyroSample(x: e.x, y: e.y, z: e.z));
  }
}
