import 'dart:async';

import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';
import 'package:air_remote/features/pairing/domain/usecases/confirm_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/describe_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/open_bluetooth_settings.dart';
import 'package:air_remote/features/pairing/domain/usecases/request_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/watch_dropped_connections.dart';
import 'package:air_remote/features/pairing/domain/usecases/watch_incoming_connections.dart';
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
    when(() => repository.describe(any()))
        .thenAnswer((call) => call.positionalArguments.single as HostDevice);
  });

  ConnectionBloc build() => ConnectionBloc(
    requestPairing: RequestPairing(repository),
    confirmPairing: ConfirmPairing(repository),
    describeHost: DescribeHost(repository),
    disconnectFromHost: DisconnectFromHost(repository),
    openBluetoothSettings: OpenBluetoothSettings(repository),
    watchIncomingConnections: WatchIncomingConnections(repository),
    watchDroppedConnections: WatchDroppedConnections(repository),
    timeout: const Duration(milliseconds: 50),
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'asks for confirmation of the pairing code',
    setUp: () =>
        when(() => repository.requestPairing(any()))
            .thenAnswer((_) async => const CompareCode('123456')),
    build: build,
    act: (bloc) => bloc.add(const ConnectionRequested(testHost)),
    expect: () => [
      const ConnectionInProgress(testHost),
      const ConnectionAwaitingConfirmation(host: testHost, code: '123456'),
    ],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'connects straight away when there is no code to confirm',
    setUp: () {
      when(() => repository.requestPairing(any()))
          .thenAnswer((_) async => const NoPrompt());
      when(() => repository.confirmPairing(code: any(named: 'code')))
          .thenAnswer((_) async {});
    },
    build: build,
    act: (bloc) => bloc.add(const ConnectionRequested(testHost)),
    expect: () => [
      const ConnectionInProgress(testHost),
      const ConnectionEstablished(testHost),
    ],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'emits failed when requesting pairing throws',
    setUp: () =>
        when(() => repository.requestPairing(any()))
            .thenAnswer((_) async => throw Exception('refused')),
    build: build,
    act: (bloc) => bloc.add(const ConnectionRequested(testHost)),
    expect: () => [
      const ConnectionInProgress(testHost),
      const ConnectionFailed(),
    ],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'a host that does not answer in time fails, and the attempt is stopped',
    setUp: () {
      when(() => repository.requestPairing(any()))
          .thenAnswer((_) => Completer<PairingPrompt>().future);
      when(() => repository.disconnect()).thenAnswer((_) async {});
    },
    build: build,
    act: (bloc) => bloc.add(const ConnectionRequested(testHost)),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      const ConnectionInProgress(testHost),
      const ConnectionFailed(timedOut: true),
    ],
    verify: (_) => verify(() => repository.disconnect()).called(1),
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'a code that takes too long fails too, even if stopping fails',
    setUp: () {
      when(() => repository.confirmPairing(code: any(named: 'code')))
          .thenAnswer((_) => Completer<void>().future);
      when(() => repository.disconnect())
          .thenAnswer((_) async => throw Exception('nothing open'));
    },
    build: build,
    seed: () => const ConnectionAwaitingCode(testHost),
    act: (bloc) => bloc.add(const ConnectionCodeEntered('A1B2C3')),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      const ConnectionInProgress(testHost),
      const ConnectionFailed(timedOut: true),
    ],
  );

  test('a host gets twenty seconds per step by default', () {
    expect(ConnectionBloc.defaultTimeout, const Duration(seconds: 20));
  });

  blocTest<ConnectionBloc, ConnectionState>(
    'establishes the connection once confirmed',
    setUp: () =>
        when(() => repository.confirmPairing(code: any(named: 'code')))
            .thenAnswer((_) async {}),
    build: build,
    seed: () =>
        const ConnectionAwaitingConfirmation(host: testHost, code: '123456'),
    act: (bloc) => bloc.add(const ConnectionConfirmed()),
    expect: () => [const ConnectionEstablished(testHost)],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'emits failed when confirming throws',
    setUp: () =>
        when(() => repository.confirmPairing(code: any(named: 'code')))
            .thenAnswer((_) async => throw Exception('bond failed')),
    build: build,
    seed: () =>
        const ConnectionAwaitingConfirmation(host: testHost, code: '123456'),
    act: (bloc) => bloc.add(const ConnectionConfirmed()),
    expect: () => [const ConnectionFailed()],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'ignores a confirmation when nothing is pending',
    build: build,
    act: (bloc) => bloc.add(const ConnectionConfirmed()),
    expect: () => <ConnectionState>[],
    verify: (_) =>
        verifyNever(() => repository.confirmPairing(code: any(named: 'code'))),
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'cancelling disconnects and returns to idle',
    setUp: () => when(() => repository.disconnect()).thenAnswer((_) async {}),
    build: build,
    seed: () =>
        const ConnectionAwaitingConfirmation(host: testHost, code: '123456'),
    act: (bloc) => bloc.add(const ConnectionCancelled()),
    expect: () => [const ConnectionIdle()],
    verify: (_) => verify(() => repository.disconnect()).called(1),
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'disconnects an established connection',
    setUp: () => when(() => repository.disconnect()).thenAnswer((_) async {}),
    build: build,
    seed: () => const ConnectionEstablished(testHost),
    act: (bloc) => bloc.add(const DisconnectionRequested()),
    expect: () => [const ConnectionIdle()],
  );

  group('failures in a row', () {
    void failPairing() =>
        when(() => repository.requestPairing(any()))
            .thenAnswer((_) async => throw Exception('refused'));

    blocTest<ConnectionBloc, ConnectionState>(
      'are counted, and the third one asks for help',
      setUp: failPairing,
      build: build,
      act: (bloc) async {
        for (var i = 0; i < ConnectionFailed.helpAfter; i++) {
          bloc.add(const ConnectionRequested(testHost));
          await Future<void>.delayed(Duration.zero);
        }
      },
      expect: () => [
        const ConnectionInProgress(testHost),
        const ConnectionFailed(),
        const ConnectionInProgress(testHost),
        const ConnectionFailed(failures: 2),
        const ConnectionInProgress(testHost),
        const ConnectionFailed(failures: 3),
      ],
      verify: (bloc) {
        final state = bloc.state as ConnectionFailed;
        expect(state.needsHelp, isTrue);
        expect(const ConnectionFailed(failures: 2).needsHelp, isFalse);
      },
    );

    blocTest<ConnectionBloc, ConnectionState>(
      'start again after a connection',
      setUp: () {
        when(() => repository.requestPairing(any()))
            .thenAnswer((_) async => const NoPrompt());
        when(() => repository.confirmPairing(code: any(named: 'code')))
            .thenAnswer((_) async {});
      },
      build: build,
      act: (bloc) async {
        failPairing();
        bloc.add(const ConnectionRequested(testHost));
        await Future<void>.delayed(Duration.zero);
        when(() => repository.requestPairing(any()))
            .thenAnswer((_) async => const NoPrompt());
        bloc.add(const ConnectionRequested(testHost));
        await Future<void>.delayed(Duration.zero);
        failPairing();
        bloc.add(const ConnectionRequested(testHost));
      },
      skip: 4,
      expect: () => [
        const ConnectionInProgress(testHost),
        const ConnectionFailed(),
      ],
    );

    blocTest<ConnectionBloc, ConnectionState>(
      'start again when the Bluetooth settings are opened',
      setUp: () {
        failPairing();
        when(() => repository.openBluetoothSettings()).thenAnswer((_) async {});
      },
      build: build,
      act: (bloc) async {
        bloc.add(const ConnectionRequested(testHost));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const BluetoothSettingsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ConnectionRequested(testHost));
      },
      expect: () => [
        const ConnectionInProgress(testHost),
        const ConnectionFailed(),
        const ConnectionIdle(),
        const ConnectionInProgress(testHost),
        const ConnectionFailed(),
      ],
      verify: (_) => verify(() => repository.openBluetoothSettings()).called(1),
    );
  });

  blocTest<ConnectionBloc, ConnectionState>(
    'a host that connects by itself is a connection',
    setUp: () =>
        when(() => repository.incomingConnections())
            .thenAnswer((_) => Stream.value(testHost)),
    build: build,
    act: (bloc) => bloc.add(const IncomingConnectionsWatched()),
    expect: () => [const ConnectionEstablished(testHost)],
  );

  blocTest<ConnectionBloc, ConnectionState>(
    'a host that hangs up ends the connection; others are ignored',
    setUp: () => when(() => repository.droppedConnections())
        .thenAnswer((_) => Stream.fromIterable(['OTHER', testHost.address])),
    build: build,
    seed: () => const ConnectionEstablished(testHost),
    act: (bloc) => bloc.add(const IncomingConnectionsWatched()),
    expect: () => [const ConnectionLost(testHost)],
  );

  test('a lost connection names its host', () {
    expect(const ConnectionLost(testHost).props, [testHost]);
  });

  group('a code typed from the TV', () {
    blocTest<ConnectionBloc, ConnectionState>(
      'asks for the code, then connects with it',
      setUp: () {
        when(() => repository.requestPairing(any()))
            .thenAnswer((_) async => const EnterCode());
        when(() => repository.confirmPairing(code: any(named: 'code')))
            .thenAnswer((_) async {});
      },
      build: build,
      act: (bloc) async {
        bloc.add(const ConnectionRequested(testHost));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ConnectionCodeEntered('A1B2C3'));
      },
      expect: () => [
        const ConnectionInProgress(testHost),
        const ConnectionAwaitingCode(testHost),
        const ConnectionInProgress(testHost),
        const ConnectionEstablished(testHost),
      ],
      verify: (_) =>
          verify(() => repository.confirmPairing(code: 'A1B2C3')).called(1),
    );

    blocTest<ConnectionBloc, ConnectionState>(
      'a refused code fails',
      setUp: () =>
          when(() => repository.confirmPairing(code: any(named: 'code')))
              .thenAnswer((_) async => throw Exception('bad secret')),
      build: build,
      seed: () => const ConnectionAwaitingCode(testHost),
      act: (bloc) => bloc.add(const ConnectionCodeEntered('000000')),
      expect: () => [
        const ConnectionInProgress(testHost),
        const ConnectionFailed(),
      ],
    );

    blocTest<ConnectionBloc, ConnectionState>(
      'a code without a question is ignored',
      build: build,
      act: (bloc) => bloc.add(const ConnectionCodeEntered('000000')),
      expect: () => const <ConnectionState>[],
    );
  });
}
