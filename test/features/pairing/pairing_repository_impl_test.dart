import 'package:air_remote/features/pairing/data/datasources/bluetooth_data_source.dart';
import 'package:air_remote/features/pairing/data/repositories/pairing_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockDataSource extends Mock implements BluetoothDataSource;

void main() {
  late _MockDataSource dataSource;
  late PairingRepositoryImpl repository;

  setUp(() {
    dataSource = _MockDataSource();
    repository = PairingRepositoryImpl(dataSource);
    when(() => dataSource.requestPairing(any()))
        .thenAnswer((_) async => '111222');
    when(() => dataSource.confirmPairing()).thenAnswer((_) async {});
    when(() => dataSource.disconnect()).thenAnswer((_) async {});
  });

  test('scanForHosts delegates to the data source', () {
    when(() => dataSource.scan()).thenAnswer((_) => Stream.value([testHost]));
    expect(repository.scanForHosts(), emits([testHost]));
  });

  test('requestPairing returns the code for the host address', () async {
    expect(await repository.requestPairing(testHost), '111222');
    verify(() => dataSource.requestPairing(testHost.address)).called(1);
  });

  test('a confirmed host appears in pairedHosts once', () async {
    await repository.requestPairing(testHost);
    await repository.confirmPairing();
    await repository.requestPairing(testHost);
    await repository.confirmPairing();
    expect(await repository.pairedHosts(), [testHost]);
  });

  test('a cancelled pairing is not remembered', () async {
    await repository.requestPairing(testHost);
    await repository.disconnect();
    await repository.confirmPairing();
    expect(await repository.pairedHosts(), isEmpty);
  });
}
