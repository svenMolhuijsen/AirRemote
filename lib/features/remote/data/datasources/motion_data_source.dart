import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';

abstract interface class MotionDataSource {
  Stream<GyroSample> gyroscope();
}
