import 'dart:async';

import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/domain/usecases/load_settings.dart';
import 'package:air_remote/features/settings/domain/usecases/save_settings.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  const new({this.settings = const AppSettings(), this.loaded = false});

  final AppSettings settings;

  /// False until the saved settings have been read.
  final bool loaded;

  @override
  List<Object> get props => [settings, loaded];
}

/// The user's settings. Every change is saved right away.
class SettingsCubit extends Cubit<SettingsState> {
  new({required LoadSettings loadSettings, required SaveSettings saveSettings})
    : _load = loadSettings,
      _save = saveSettings,
      super(const SettingsState());

  final LoadSettings _load;
  final SaveSettings _save;

  Future<void> load() async =>
      emit(SettingsState(settings: await _load(), loaded: true));

  void _update(AppSettings settings) {
    emit(SettingsState(settings: settings, loaded: state.loaded));
    unawaited(_save(settings));
  }

  void setAppearance(Appearance value) =>
      _update(state.settings.copyWith(appearance: value));

  void setHaptics({required bool value}) =>
      _update(state.settings.copyWith(haptics: value));

  void setAutoReconnect({required bool value}) =>
      _update(state.settings.copyWith(autoReconnect: value));

  void setSensitivity(double value) =>
      _update(state.settings.copyWith(sensitivity: value));

  void setGyroEnabled({required bool value}) =>
      _update(state.settings.copyWith(gyroEnabled: value));

  /// Shows or hides a tab. The last tab that is shown cannot be hidden.
  void setModeVisible(RemoteMode mode, {required bool visible}) {
    final hidden = {...state.settings.hiddenModes};
    if (visible) {
      hidden.remove(mode);
    } else {
      if (hidden.length + 1 >= RemoteMode.values.length) return;
      hidden.add(mode);
    }
    _update(state.settings.copyWith(hiddenModes: hidden));
  }

  /// Remembers [host] as the device to reconnect to next time.
  void rememberHost(HostDevice host) {
    if (state.settings.lastHost == host) return;
    _update(state.settings.copyWith(lastHost: host));
  }
}
