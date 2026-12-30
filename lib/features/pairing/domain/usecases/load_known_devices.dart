import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/known_devices_repository.dart';

class LoadKnownDevices {
  const new(this._repository);

  final KnownDevicesRepository _repository;

  Future<List<KnownDevice>> call() => _repository.load();
}
