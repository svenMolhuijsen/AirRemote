import 'dart:async';

import 'package:air_remote/core/googletv/google_tv_client.dart';
import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/core/googletv/google_tv_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockClient extends Mock implements GoogleTvClient;

class _MockStore extends Mock implements GoogleTvStore;

class _MockPairing extends Mock implements GoogleTvPairing;

class _MockSession extends Mock implements GoogleTvSession;

class _MockVoice extends Mock implements GoogleTvVoice;

void main() {
  const host = '192.168.1.20';
  late _MockClient client;
  late _MockStore store;
  late _MockPairing pairing;
  late _MockSession session;
  late Completer<bool> ended;
  late GoogleTvLink link;

  setUp(() {
    client = _MockClient();
    store = _MockStore();
    pairing = _MockPairing();
    session = _MockSession();
    ended = Completer<bool>();
    when(() => store.identity()).thenAnswer((_) async => 'PEM');
    when(() => store.saveIdentity(any())).thenAnswer((_) async {});
    when(() => store.fingerprint(any())).thenAnswer((_) async => null);
    when(() => store.saveFingerprint(any(), any())).thenAnswer((_) async {});
    when(
      () => client.startPairing(
        any(),
        identity: any(named: 'identity'),
        clientName: any(named: 'clientName'),
      ),
    ).thenAnswer((_) async => pairing);
    when(
      () => client.connect(
        any(),
        identity: any(named: 'identity'),
        fingerprint: any(named: 'fingerprint'),
      ),
    ).thenAnswer((_) async => session);
    when(() => pairing.finish(any())).thenAnswer((_) async => 'FP');
    when(() => pairing.cancel()).thenAnswer((_) async {});
    when(() => session.ended).thenAnswer((_) => ended.future);
    when(() => session.close()).thenAnswer((_) async {});
    when(() => session.typing).thenAnswer((_) => const Stream.empty());
    link = GoogleTvLink(client: client, store: store);
  });

  test('a new TV shows a code; the code pairs and connects', () async {
    expect(await link.open(host), isFalse);
    verify(
      () => client.startPairing(host, identity: 'PEM', clientName: 'AirRemote'),
    ).called(1);
    expect(link.isConnected, isFalse);

    await link.finish('A1B2C3');
    verify(() => pairing.finish('A1B2C3')).called(1);
    verify(() => store.saveFingerprint(host, 'FP')).called(1);
    verify(() => client.connect(host, identity: 'PEM', fingerprint: 'FP'))
        .called(1);
    expect(link.isConnected, isTrue);

    link
      ..press(19)
      ..type('hi')
      ..openLink('https://www.youtube.com');
    verify(() => session.press(19)).called(1);
    verify(() => session.type('hi')).called(1);
    verify(() => session.openLink('https://www.youtube.com')).called(1);
  });

  test('a TV paired before connects without a code', () async {
    when(() => store.fingerprint(host)).thenAnswer((_) async => 'FP');
    expect(await link.open(host), isTrue);
    expect(link.isConnected, isTrue);
    verifyNever(
      () => client.startPairing(
        any(),
        identity: any(named: 'identity'),
        clientName: any(named: 'clientName'),
      ),
    );
    // finish has nothing to do then.
    await link.finish('000000');
    verifyNever(() => pairing.finish(any()));
  });

  test('a TV that forgot the phone is paired again', () async {
    when(() => store.fingerprint(host)).thenAnswer((_) async => 'OLD');
    when(
      () => client.connect(
        host,
        identity: any(named: 'identity'),
        fingerprint: 'OLD',
      ),
    ).thenAnswer((_) async => throw Exception('unknown client'));
    expect(await link.open(host), isFalse);
  });

  test('makes and keeps an identity the first time', () async {
    when(() => store.identity()).thenAnswer((_) async => null);
    when(() => client.newIdentity()).thenAnswer((_) async => 'NEW');
    await link.open(host);
    verify(() => store.saveIdentity('NEW')).called(1);
  });

  test('a TV that hangs up is reported; closing is not', () async {
    when(() => store.fingerprint(host)).thenAnswer((_) async => 'FP');
    final dropped = <String>[];
    link.dropped.listen(dropped.add);
    await link.open(host);
    ended.complete(true);
    await Future<void>.delayed(Duration.zero);
    expect(dropped, [host]);
    expect(link.isConnected, isFalse);

    ended = Completer<bool>();
    await link.open(host);
    await link.close();
    ended.complete(false);
    await Future<void>.delayed(Duration.zero);
    expect(dropped, [host]);
  });

  test('an old session ending does not touch a newer one', () async {
    when(() => store.fingerprint(host)).thenAnswer((_) async => 'FP');
    final first = Completer<bool>();
    when(() => session.ended).thenAnswer((_) => first.future);
    await link.open(host);
    final second = _MockSession();
    when(() => second.ended).thenAnswer((_) => Completer<bool>().future);
    when(() => second.typing).thenAnswer((_) => const Stream.empty());
    when(
      () => client.connect(
        any(),
        identity: any(named: 'identity'),
        fingerprint: any(named: 'fingerprint'),
      ),
    ).thenAnswer((_) async => second);
    await link.open(host);
    first.complete(true);
    await Future<void>.delayed(Duration.zero);
    expect(link.isConnected, isTrue);
  });

  test('closing a pairing cancels it; browsing is the client', () async {
    when(() => client.browse()).thenAnswer(
      (_) => Stream.value(const [GoogleTvService(name: 'TV', host: host)]),
    );
    expect(
      link.browse(),
      emits(const [GoogleTvService(name: 'TV', host: host)]),
    );
    await link.open(host);
    await link.close();
    verify(() => pairing.cancel()).called(1);
    // Keys without a session go nowhere.
    link.press(3);
    verifyNever(() => session.press(any()));
  });

  test('typing and voice come from the open session', () async {
    final voice = _MockVoice();
    when(() => store.fingerprint(host)).thenAnswer((_) async => 'FP');
    when(() => session.startVoice()).thenAnswer((_) async => voice);
    when(() => session.typing).thenAnswer((_) => Stream.value(true));
    final typing = <bool>[];
    link.typing.listen(typing.add);
    expect(await link.startVoice(), isNull);
    await link.open(host);
    await Future<void>.delayed(Duration.zero);
    expect(typing, [true]);
    expect(await link.startVoice(), voice);
  });

  test('what the TV says about itself comes from the open session', () async {
    const info = GoogleTvInfo(vendor: 'Google', model: 'Chromecast');
    when(() => store.fingerprint(host)).thenAnswer((_) async => 'FP');
    when(() => session.info).thenReturn(info);
    expect(link.info, isNull);
    await link.open(host);
    expect(link.info, info);
    expect(link.info, isNot(const GoogleTvInfo(vendor: 'Sony')));
  });
}
