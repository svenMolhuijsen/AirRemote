import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';

/// Boundary to hosts on the home network, such as a Google TV.
abstract interface class WifiDataSource {
  /// The hosts found on the network, each time the list changes.
  Stream<List<HostDevice>> scan();

  Future<PairingPrompt> requestPairing(HostDevice host);

  Future<void> confirmPairing({String? code});

  /// [host] with what the open connection says about it.
  HostDevice describe(HostDevice host);

  Future<void> disconnect();

  /// Addresses of hosts that closed a working connection themselves.
  Stream<String> droppedConnections();
}
