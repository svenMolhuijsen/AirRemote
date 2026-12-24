import 'package:air_remote/features/pairing/domain/usecases/connect_to_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

void main() {
  late MockPairingRepository repository;

  setUpAll(() => registerFallbackValue(testHost));

  setUp(() {
    repository = MockPairingRepository();
  });

  ConnectionBloc build() => ConnectionBloc(
    connectToHost: ConnectToHost(repository),
    disconnectFromHost: DisconnectFromHost(repository),
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'connects to a host',
    setUp: () => when(() => repository.connect(any())).thenAnswer((_) async {}),
    build: build,
    act: (bloc) => bloc.add(const ConnectionRequested(testHost)),
    expect: () => [
      const ConnectionInProgress(testHost),
      const ConnectionEstablished(testHost),
    ],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'emits failed when connecting throws',
    setUp: () =>
        when(() => repository.connect(any()))
            .thenAnswer((_) async => throw Exception('refused')),
    build: build,
    act: (bloc) => bloc.add(const ConnectionRequested(testHost)),
    expect: () => [
      const ConnectionInProgress(testHost),
      const ConnectionFailed(),
    ],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'disconnects',
    setUp: () => when(() => repository.disconnect()).thenAnswer((_) async {}),
    build: build,
    seed: () => const ConnectionEstablished(testHost),
    act: (bloc) => bloc.add(const DisconnectionRequested()),
    expect: () => [const ConnectionIdle()],
    verify: (_) => verify(() => repository.disconnect()).called(1),
  );
}
