import 'package:air_remote/core/input/remote_mode.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/usecases/pick_start_mode.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

/// The mode the remote shows, and the tabs it can show.
class RemoteModeState extends Equatable {
  const new({this.mode = RemoteMode.pointer, this.tabs = RemoteMode.values});

  final RemoteMode mode;

  /// The modes on the tab bar, in order: the ones the user shows that make
  /// sense over the link.
  final List<RemoteMode> tabs;

  @override
  List<Object> get props => [mode, tabs];
}

/// The mode the remote shows, and the tabs it can show.
class RemoteModeCubit extends Cubit<RemoteModeState> {
  new({this._pickStartMode = const PickStartMode()})
    : super(const RemoteModeState());

  final PickStartMode _pickStartMode;

  /// The mode to go back to when the TV's keyboard closes again, if the
  /// remote switched to the keyboard for it.
  RemoteMode? _beforeTyping;

  void select(RemoteMode mode) =>
      emit(RemoteModeState(mode: mode, tabs: state.tabs));

  /// A new connection to a host of [kind] with [tabs]: start in the mode
  /// that suits it.
  void startFor(HostKind kind, List<RemoteMode> tabs) {
    _beforeTyping = null;
    emit(
      RemoteModeState(
        mode: _pickStartMode(kind: kind, visible: tabs),
        tabs: tabs,
      ),
    );
  }

  /// The tabs shown changed: leave a hidden mode for the first one shown.
  void keepVisible(List<RemoteMode> tabs) => emit(
    RemoteModeState(
      mode: tabs.contains(state.mode) ? state.mode : tabs.first,
      tabs: tabs,
    ),
  );

  /// A text field on the TV took the focus ([typing]) or let it go: show
  /// the keyboard tab while it types, and leave it once the TV is done.
  void followTyping({required bool typing}) {
    final mode = state.mode;
    if (typing) {
      if (mode == RemoteMode.keyboard ||
          !state.tabs.contains(RemoteMode.keyboard)) {
        return;
      }
      _beforeTyping = mode;
      select(RemoteMode.keyboard);
    } else {
      // Typed and sent (Enter): back to where the user was, or to the
      // first tab when they opened the keyboard themselves.
      final back = _beforeTyping ?? state.tabs.first;
      _beforeTyping = null;
      if (mode == RemoteMode.keyboard) select(back);
    }
  }
}
