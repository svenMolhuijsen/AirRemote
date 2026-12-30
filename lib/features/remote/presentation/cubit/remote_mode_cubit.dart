import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/domain/usecases/pick_start_mode.dart';
import 'package:bloc/bloc.dart';

/// The mode the remote shows.
class RemoteModeCubit extends Cubit<RemoteMode> {
  new({this._pickStartMode = const PickStartMode()})
    : super(RemoteMode.pointer);

  final PickStartMode _pickStartMode;

  void select(RemoteMode mode) => emit(mode);

  /// A new connection to a host of [kind]: start in the mode that suits it.
  void startFor(HostKind kind, List<RemoteMode> visible) =>
      emit(_pickStartMode(kind: kind, visible: visible));

  /// The tabs shown changed: leave a hidden mode for the first one shown.
  void keepVisible(List<RemoteMode> visible) {
    if (!visible.contains(state)) emit(visible.first);
  }
}
