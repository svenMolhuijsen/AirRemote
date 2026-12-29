import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:bloc/bloc.dart';

class RemoteModeCubit extends Cubit<RemoteMode> {
  new() : super(RemoteMode.trackpad);

  void select(RemoteMode mode) => emit(mode);
}
