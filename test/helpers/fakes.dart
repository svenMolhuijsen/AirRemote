import 'package:air_remote/core/hid/hid_channel.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPairingRepository extends Mock implements PairingRepository;

class MockRemoteInputRepository extends Mock implements RemoteInputRepository;

class MockMotionRepository extends Mock implements MotionRepository;

const testHost = HostDevice(address: 'AA:BB', name: 'Test laptop');

class MockHidChannel extends Mock implements HidChannel;
