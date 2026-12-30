import 'dart:async';

import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/datasources/wifi_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

/// Pairs over Bluetooth, and over the home network when [_wifi] is given,
/// and tells [_active] which link carries the connection.
class PairingRepositoryImpl implements PairingRepository {
  new(this._bluetooth, {required this._active, this._wifi});

  final BluetoothDataSource _bluetooth;
  final WifiDataSource? _wifi;
  final ActiveLink _active;

  /// The link of the host a pairing was started with.
  HostLink _pending = HostLink.bluetooth;

  @override
  Stream<List<HostDevice>> scanForHosts() {
    final wifi = _wifi;
    if (wifi == null) return _bluetooth.scan();
    var nearby = const <HostDevice>[];
    var network = const <HostDevice>[];
    StreamSubscription<List<HostDevice>>? fromBluetooth;
    StreamSubscription<List<HostDevice>>? fromWifi;
    late final StreamController<List<HostDevice>> out;
    void emit() => out.add([...nearby, ...network]);
    out = StreamController(
      onListen: () {
        fromBluetooth = _bluetooth.scan().listen((hosts) {
          nearby = hosts;
          emit();
        }, onError: out.addError);
        // The network is a bonus: a failure there must not hide the
        // Bluetooth hosts.
        fromWifi = wifi.scan().listen((hosts) {
          network = hosts;
          emit();
        }, onError: (Object _) {});
      },
      onCancel: () async {
        await fromBluetooth?.cancel();
        await fromWifi?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Future<PairingPrompt> requestPairing(HostDevice host) async {
    _pending = host.link;
    final wifi = _wifi;
    if (host.link == HostLink.wifi && wifi != null) {
      return await wifi.requestPairing(host);
    }
    final code = await _bluetooth.requestPairing(host.address);
    return code == null ? const NoPrompt() : CompareCode(code);
  }

  @override
  Future<void> confirmPairing({String? code}) async {
    final wifi = _wifi;
    if (_pending == HostLink.wifi && wifi != null) {
      await wifi.confirmPairing(code: code);
    } else {
      await _bluetooth.confirmPairing();
    }
    _active.value = _pending;
  }

  @override
  HostDevice describe(HostDevice host) {
    final wifi = _wifi;
    return host.link == HostLink.wifi && wifi != null
        ? wifi.describe(host)
        : host;
  }

  @override
  Future<void> disconnect() async {
    final wifi = _wifi;
    if (_active.value == HostLink.wifi && wifi != null) {
      await wifi.disconnect();
    } else {
      await _bluetooth.disconnect();
    }
    _active.value = null;
  }

  @override
  Future<void> openBluetoothSettings() => _bluetooth.openBluetoothSettings();

  @override
  Future<String> makePhoneVisible() => _bluetooth.makeVisible();

  /// Only Bluetooth hosts connect by themselves.
  @override
  Stream<HostDevice> incomingConnections() =>
      _bluetooth.incomingConnections().map((host) {
        _active.value = HostLink.bluetooth;
        return host;
      });

  @override
  Stream<String> droppedConnections() {
    final wifi = _wifi;
    if (wifi == null) return _bluetooth.droppedConnections();
    late final StreamController<String> out;
    final subscriptions = <StreamSubscription<String>>[];
    out = StreamController(
      onListen: () {
        for (final source in [
          _bluetooth.droppedConnections(),
          wifi.droppedConnections(),
        ]) {
          subscriptions.add(source.listen(out.add, onError: out.addError));
        }
      },
      onCancel: () async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
      },
    );
    return out.stream;
  }
}
