part of 'host_scan_cubit.dart';

sealed class HostScanState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class HostScanInitial extends HostScanState {
  const new();
}

class HostScanInProgress extends HostScanState {
  const new();
}

class HostScanSuccess extends HostScanState {
  const new(this.hosts);

  final List<HostDevice> hosts;

  @override
  List<Object?> get props => [hosts];
}

class HostScanFailure extends HostScanState {
  const new();
}
