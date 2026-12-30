import 'package:air_remote/core/googletv/google_tv_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements FlutterSecureStorage;

void main() {
  late _MockStorage storage;
  late Map<String, String> saved;
  late SecureGoogleTvStore store;

  setUp(() {
    storage = _MockStorage();
    saved = {};
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((call) async => saved[call.namedArguments[#key]]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      saved[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    store = SecureGoogleTvStore(storage: storage);
  });

  test('keeps the identity', () async {
    expect(await store.identity(), isNull);
    await store.saveIdentity('PEM');
    expect(await store.identity(), 'PEM');
  });

  test('keeps a fingerprint per TV', () async {
    expect(await store.fingerprint('a'), isNull);
    await store.saveFingerprint('a', 'FA');
    await store.saveFingerprint('b', 'FB');
    expect(await store.fingerprint('a'), 'FA');
    expect(await store.fingerprint('b'), 'FB');
  });

  test('a broken or odd entry reads as none', () async {
    saved['googletv.fingerprints'] = 'not json';
    expect(await store.fingerprint('a'), isNull);
    saved['googletv.fingerprints'] = '{"a": 1}';
    expect(await store.fingerprint('a'), isNull);
  });

  test('defaults to the platform storage', () {
    expect(SecureGoogleTvStore(), isA<GoogleTvStore>());
  });
}
