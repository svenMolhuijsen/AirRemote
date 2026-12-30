import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/core/googletv/google_tv_client.dart';
import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/pairing/data/datasources/google_tv_data_source.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLink extends Mock implements GoogleTvLink;

void main() {
  const tv = HostDevice(
    address: '192.168.1.20',
    name: 'Living room',
    kind: HostKind.tv,
    link: HostLink.wifi,
  );
  late _MockLink link;
  late GoogleTvDataSource source;

  setUp(() {
    link = _MockLink();
    source = GoogleTvDataSource(link);
    when(() => link.finish(any())).thenAnswer((_) async {});
    when(() => link.close()).thenAnswer((_) async {});
  });

  test('found TVs are Wi-Fi TV hosts', () {
    when(() => link.browse()).thenAnswer(
      (_) => Stream.value(const [
        GoogleTvService(name: 'Living room', host: '192.168.1.20'),
      ]),
    );
    expect(source.scan(), emits([tv]));
  });

  test('a TV that knows the phone asks nothing; a new one a code', () async {
    when(() => link.open(tv.address)).thenAnswer((_) async => true);
    expect(await source.requestPairing(tv), const NoPrompt());
    when(() => link.open(tv.address)).thenAnswer((_) async => false);
    expect(await source.requestPairing(tv), const EnterCode());
  });

  test('confirm, disconnect and hang-ups go to the link', () async {
    when(() => link.dropped).thenAnswer((_) => Stream.value(tv.address));
    await source.confirmPairing(code: 'A1B2C3');
    await source.confirmPairing();
    verify(() => link.finish('A1B2C3')).called(1);
    verify(() => link.finish('')).called(1);
    await source.disconnect();
    verify(() => link.close()).called(1);
    expect(source.droppedConnections(), emits(tv.address));
  });

  test('a connected TV says what it runs and which model it is', () {
    when(() => link.info).thenReturn(null);
    expect(source.describe(tv), tv);
    when(() => link.info)
        .thenReturn(const GoogleTvInfo(vendor: 'Google', model: 'Chromecast'));
    expect(
      source.describe(tv),
      tv.describedAs(platform: 'Google TV', model: 'Google Chromecast'),
    );
    expect(source.describe(tv).title, 'Google TV');
  });

  test('the launcher in front tells Google TV from Android TV', () {
    String platform({String? vendor, String? model, String? app}) =>
        GoogleTvDataSource.platformOf(
          GoogleTvInfo(vendor: vendor, model: model, app: app),
        );
    expect(
      platform(vendor: 'Sony', app: 'com.google.android.apps.tv.launcherx'),
      'Google TV',
    );
    expect(
      platform(vendor: 'Google', app: 'com.google.android.tvlauncher'),
      'Android TV',
    );
    expect(platform(app: 'com.google.android.leanbacklauncher'), 'Android TV');
    expect(platform(vendor: 'TCL', model: 'Google TV Box'), 'Google TV');
    expect(platform(model: 'Chromecast HD'), 'Google TV');
    expect(
      platform(vendor: 'NVIDIA', model: 'SHIELD Android TV'),
      'Android TV',
    );
    expect(platform(), 'Android TV');
  });

  test('the model names the maker once', () {
    String? model(String? vendor, String? model) =>
        GoogleTvDataSource.modelOf(GoogleTvInfo(vendor: vendor, model: model));
    expect(model('Sony', 'BRAVIA 4K'), 'Sony BRAVIA 4K');
    expect(model('NVIDIA', 'NVIDIA SHIELD'), 'NVIDIA SHIELD');
    expect(model('Philips', null), 'Philips');
    expect(model(null, 'Chromecast'), 'Chromecast');
    expect(model(null, null), isNull);
  });
}
