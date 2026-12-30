import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/repositories/pairing_repository.dart';

/// A host just connected, with what the connection says about it.
class DescribeHost {
  const new(this._repository);

  final PairingRepository _repository;

  HostDevice call(HostDevice host) => _repository.describe(host);
}
