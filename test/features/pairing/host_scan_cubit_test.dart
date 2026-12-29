import 'package:air_remote/features/pairing/domain/usecases/scan_for_hosts.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockPairingRepository repository;

  setUp(() {
    repository = MockPairingRepository();
  });

  HostScanCubit build() =>
      HostScanCubit(scanForHosts: ScanForHosts(repository));

  test('initial state is HostScanInitial', () {
    expect(build().state, const HostScanInitial());
  });

  blocTest<HostScanCubit, HostScanState>(
    'emits in-progress then success when hosts are found',
    setUp: () =>
        when(() => repository.scanForHosts())
            .thenAnswer((_) => Stream.value([testHost])),
    build: build,
    act: (cubit) => cubit.startScan(),
    expect: () => [
      const HostScanInProgress(),
      const HostScanSuccess([testHost]),
    ],
  );

  blocTest<HostScanCubit, HostScanState>(
    'emits failure when the scan stream errors',
    setUp: () =>
        when(() => repository.scanForHosts())
            .thenAnswer((_) => Stream.error(Exception('bluetooth off'))),
    build: build,
    act: (cubit) => cubit.startScan(),
    expect: () => [const HostScanInProgress(), const HostScanFailure()],
  );
}
