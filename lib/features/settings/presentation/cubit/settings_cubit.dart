import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  const new({this.autoReconnect = true});

  final bool autoReconnect;

  SettingsState copyWith({bool? autoReconnect}) =>
      SettingsState(autoReconnect: autoReconnect ?? this.autoReconnect);

  @override
  List<Object> get props => [autoReconnect];
}

/// Holds user settings in memory. Persistence and the actual reconnect
/// behaviour are not implemented yet.
class SettingsCubit extends Cubit<SettingsState> {
  new() : super(const SettingsState());

  void setAutoReconnect({required bool value}) =>
      emit(state.copyWith(autoReconnect: value));
}
