import 'package:air_remote/features/pairing/domain/entities/host_device.dart';

abstract interface class PairingRepository {
  /// Emits the list of nearby hosts each time it changes.
  Stream<List<HostDevice>> scanForHosts();

  Future<void> connect(HostDevice host);

  Future<void> disconnect();
}
