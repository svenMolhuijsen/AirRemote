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
    when(() => dataSource.openBluetoothSettings()).thenAnswer((_) async {});
  });

  test('scanForHosts delegates to the data source', () {
    when(() => dataSource.scan()).thenAnswer((_) => Stream.value([testHost]));
    expect(repository.scanForHosts(), emits([testHost]));
  });

  test('requestPairing returns the code for the host address', () async {
    expect(await repository.requestPairing(testHost), '111222');
    verify(() => dataSource.requestPairing(testHost.address)).called(1);
  });

  test('confirm and disconnect go to the data source', () async {
    await repository.confirmPairing();
    await repository.disconnect();
    verify(() => dataSource.confirmPairing()).called(1);
    verify(() => dataSource.disconnect()).called(1);
    await repository.openBluetoothSettings();
    verify(() => dataSource.openBluetoothSettings()).called(1);
  });

  test('visibility and incoming hosts come from the data source', () async {
    when(() => dataSource.makeVisible()).thenAnswer((_) async => 'Phone');
    when(() => dataSource.incomingConnections())
        .thenAnswer((_) => Stream.value(testHost));
    expect(await repository.makePhoneVisible(), 'Phone');
    expect(repository.incomingConnections(), emits(testHost));
    when(() => dataSource.droppedConnections())
        .thenAnswer((_) => Stream.value('AA'));
    expect(repository.droppedConnections(), emits('AA'));
  });
}
