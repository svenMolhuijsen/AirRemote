import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/usecases/get_paired_hosts.dart';
import 'package:bloc/bloc.dart';

class PairedHostsCubit extends Cubit<List<HostDevice>> {
  new({required this._getPairedHosts}) : super(const []);

  final GetPairedHosts _getPairedHosts;

  Future<void> load() async => emit(await _getPairedHosts());
}
