import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPairingRepository extends Mock implements PairingRepository;

const testHost = HostDevice(address: 'AA:BB', name: 'Test laptop');
