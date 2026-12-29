import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';

class WatchGyroscope {
  const new(this._repository);

  final MotionRepository _repository;

  Stream<GyroSample> call() => _repository.gyroscope();
}
