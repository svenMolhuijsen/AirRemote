import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPairingRepository extends Mock implements PairingRepository {
  /// Nothing connects by itself unless a test says so.
  new() {
    when(incomingConnections).thenAnswer((_) => const Stream.empty());
    when(droppedConnections).thenAnswer((_) => const Stream.empty());
    // A connection tells nothing more about a host unless a test says so.
    registerFallbackValue(testHost);
    when(() => describe(any()))
        .thenAnswer((call) => call.positionalArguments.single as HostDevice);
  }
}

class MockRemoteInputRepository extends Mock implements RemoteInputRepository;

class MockMotionRepository extends Mock implements MotionRepository;

const testHost = HostDevice(address: 'AA:BB', name: 'Test laptop');

class MockHidChannel extends Mock implements HidChannel {
  /// Nothing connects by itself unless a test says so.
  new() {
    when(incoming).thenAnswer((_) => const Stream.empty());
    when(dropped).thenAnswer((_) => const Stream.empty());
  }
}
