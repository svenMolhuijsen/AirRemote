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
  });

  test('scanForHosts delegates to the data source', () {
    when(() => dataSource.scan()).thenAnswer((_) => Stream.value([testHost]));
    expect(repository.scanForHosts(), emits([testHost]));
  });

  test('connect passes the host address', () async {
    when(() => dataSource.connect(any())).thenAnswer((_) async {});
    await repository.connect(testHost);
    verify(() => dataSource.connect(testHost.address)).called(1);
  });

  test('disconnect delegates to the data source', () async {
    when(() => dataSource.disconnect()).thenAnswer((_) async {});
    await repository.disconnect();
    verify(() => dataSource.disconnect()).called(1);
  });
}
