import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/known_device.dart';

/// The device to reconnect to when the app starts: the one used last, if
/// the user wants to reconnect at all.
class PickReconnectTarget {
  const new();

  /// [devices] come last used first.
  HostDevice? call({
    required bool autoReconnect,
    required List<KnownDevice> devices,
  }) => autoReconnect && devices.isNotEmpty ? devices.first.host : null;
}
