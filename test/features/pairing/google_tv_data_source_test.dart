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
}
