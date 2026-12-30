import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';

abstract interface class PairingRepository {
  /// Emits the list of nearby hosts each time it changes, over Bluetooth
  /// and the home network together.
  Stream<List<HostDevice>> scanForHosts();

  /// Starts pairing with [host] and says what the user has to do first.
  Future<PairingPrompt> requestPairing(HostDevice host);

  /// Completes the pairing started by [requestPairing] and opens the
  /// connection. [code] is what the user typed for an [EnterCode].
  Future<void> confirmPairing({String? code});

  /// [host] with what the connection just opened says about it, such as
  /// the system a TV over Wi-Fi runs.
  HostDevice describe(HostDevice host);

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
