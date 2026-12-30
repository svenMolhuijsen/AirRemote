import 'package:air_remote/features/pairing/domain/entities/known_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/known_devices_repository.dart';

class SaveKnownDevices {
  const new(this._repository);

  final KnownDevicesRepository _repository;

  Future<void> call(List<KnownDevice> devices) => _repository.save(devices);
}
