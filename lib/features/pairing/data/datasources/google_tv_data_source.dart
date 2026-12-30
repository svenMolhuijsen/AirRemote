import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/pairing/data/datasources/wifi_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';

/// Google TVs on the home network, through their remote service.
class GoogleTvDataSource implements WifiDataSource {
  const new(this._link);

  final GoogleTvLink _link;

  @override
  Stream<List<HostDevice>> scan() => _link.browse().map(
    (services) => [
      for (final service in services)
        HostDevice(
          address: service.host,
          name: service.name,
          kind: HostKind.tv,
          link: HostLink.wifi,
        ),
    ],
  );

  @override
  Future<PairingPrompt> requestPairing(HostDevice host) async =>
      await _link.open(host.address) ? const NoPrompt() : const EnterCode();

  @override
  Future<void> confirmPairing({String? code}) => _link.finish(code ?? '');

  @override
  Future<void> disconnect() => _link.close();

  @override
  Stream<String> droppedConnections() => _link.dropped;
}
