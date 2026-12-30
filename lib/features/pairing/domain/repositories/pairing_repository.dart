import 'package:air_remote/features/pairing/domain/entities/host_device.dart';

abstract interface class PairingRepository {
  /// Emits the list of nearby hosts each time it changes.
  Stream<List<HostDevice>> scanForHosts();

  /// Starts pairing. Returns the code the user compares on the laptop, or
  /// null when there is no code to show (for example when already paired).
  Future<String?> requestPairing(HostDevice host);

  /// Completes the pairing started by [requestPairing].
  Future<void> confirmPairing();

  /// Cancels a pending pairing or closes the active connection.
  Future<void> disconnect();

  /// Opens the phone's Bluetooth settings, where the user can switch
  /// Bluetooth off and on; an app may not do that itself.
  Future<void> openBluetoothSettings();

  /// Makes the phone visible to laptops and TVs looking for it, for a
  /// while. Returns the name they see it under.
  Future<String> makePhoneVisible();

  /// Hosts that connected to the phone by themselves.
  Stream<HostDevice> incomingConnections();

  /// Addresses of hosts that closed a working connection themselves.
  Stream<String> droppedConnections();
}
