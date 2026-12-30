import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/core/googletv/google_tv_client.dart';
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
  HostDevice describe(HostDevice host) {
    final info = _link.info;
    if (info == null) return host;
    return host.describedAs(platform: platformOf(info), model: modelOf(info));
  }

  /// Google TV or Android TV: the launcher in front tells, else the maker,
  /// as Google's own players all run Google TV.
  static String platformOf(GoogleTvInfo info) {
    const googleTv = 'Google TV';
    const androidTv = 'Android TV';
    switch (info.app) {
      case 'com.google.android.apps.tv.launcherx':
        return googleTv;
      case 'com.google.android.tvlauncher' ||
          'com.google.android.leanbacklauncher':
        return androidTv;
    }
    final vendor = info.vendor?.toLowerCase() ?? '';
    final model = info.model?.toLowerCase() ?? '';
    return vendor == 'google' ||
            model.contains('chromecast') ||
            model.contains('google tv')
        ? googleTv
        : androidTv;
  }

  /// The maker and the model, without saying the maker twice; null when
  /// the TV said neither.
  static String? modelOf(GoogleTvInfo info) {
    final vendor = info.vendor?.trim() ?? '';
    final model = info.model?.trim() ?? '';
    if (model.toLowerCase().startsWith(vendor.toLowerCase())) {
      return model.isEmpty ? null : model;
    }
    return model.isEmpty ? vendor : '$vendor $model';
  }

  @override
  Future<void> disconnect() => _link.close();

  @override
  Stream<String> droppedConnections() => _link.dropped;
}
