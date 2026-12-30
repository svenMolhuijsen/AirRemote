import 'dart:async';

import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/usecases/scan_for_hosts.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'host_scan_state.dart';

class HostScanCubit extends Cubit<HostScanState> {
  new({required this._scanForHosts}) : super(const HostScanInitial());

  final ScanForHosts _scanForHosts;
  StreamSubscription<List<HostDevice>>? _subscription;

  Future<void> startScan() async {
    await _subscription?.cancel();
    emit(const HostScanInProgress());
    _subscription = _scanForHosts().listen(
      (hosts) => emit(HostScanSuccess(hosts)),
      onError: (Object _) => emit(const HostScanFailure()),
    );
  }

  /// Stops looking, which ends the phone's Bluetooth discovery.
  Future<void> stopScan() async {
    await _subscription?.cancel();
    _subscription = null;
    emit(const HostScanInitial());
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
