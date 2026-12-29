import 'package:air_remote/features/remote/data/datasources/motion_data_source.dart';
import 'package:air_remote/features/remote/domain/entities/gyro_sample.dart';
import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';

class MotionRepositoryImpl implements MotionRepository {
  const new(this._dataSource);

  final MotionDataSource _dataSource;

  @override
  Stream<GyroSample> gyroscope() => _dataSource.gyroscope();
}
