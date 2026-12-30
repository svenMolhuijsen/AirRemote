import 'package:air_remote/features/pairing/domain/entities/known_device.dart';

abstract interface class KnownDevicesRepository {
  Future<List<KnownDevice>> load();

  Future<void> save(List<KnownDevice> devices);
}
