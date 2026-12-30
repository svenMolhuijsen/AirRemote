import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';
import 'package:air_remote/features/pairing/domain/usecases/confirm_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/describe_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/open_bluetooth_settings.dart';
import 'package:air_remote/features/pairing/domain/usecases/request_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/watch_dropped_connections.dart';
import 'package:air_remote/features/pairing/domain/usecases/watch_incoming_connections.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'connection_event.dart';
part 'connection_state.dart';

class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  new({
    required this._requestPairing,
    required this._confirmPairing,
    required this._describeHost,
    required this._disconnectFromHost,
    required this._openBluetoothSettings,
    required this._watchIncomingConnections,
    required this._watchDroppedConnections,
  }) : super(const ConnectionIdle()) {
    on<ConnectionRequested>(_onConnectionRequested);
    on<ConnectionConfirmed>(_onConnectionConfirmed);
    on<ConnectionCodeEntered>(_onConnectionCodeEntered);
    on<ConnectionCancelled>(_onDisconnect);
    on<DisconnectionRequested>(_onDisconnect);
    on<BluetoothSettingsRequested>(_onBluetoothSettingsRequested);
    on<IncomingConnectionsWatched>(_onIncomingConnectionsWatched);
  }

  final RequestPairing _requestPairing;
  final ConfirmPairing _confirmPairing;
  final DescribeHost _describeHost;
  final DisconnectFromHost _disconnectFromHost;
  final OpenBluetoothSettings _openBluetoothSettings;
  final WatchIncomingConnections _watchIncomingConnections;
  final WatchDroppedConnections _watchDroppedConnections;

  /// Failed attempts in a row; a connection resets it.
  int _failures = 0;

  void _fail(Emitter<ConnectionState> emit) =>
      emit(ConnectionFailed(failures: ++_failures));

  void _connected(HostDevice host, Emitter<ConnectionState> emit) {
    _failures = 0;
    emit(ConnectionEstablished(_describeHost(host)));
  }

  Future<void> _onConnectionRequested(
    ConnectionRequested event,
    Emitter<ConnectionState> emit,
  ) async {
    emit(ConnectionInProgress(event.host));
    try {
      switch (await _requestPairing(event.host)) {
        case CompareCode(:final code):
          emit(ConnectionAwaitingConfirmation(host: event.host, code: code));
        case EnterCode():
          emit(ConnectionAwaitingCode(event.host));
        case NoPrompt():
          await _confirmPairing();
          _connected(event.host, emit);
      }
    } on Object {
      _fail(emit);
    }
  }

  Future<void> _onConnectionCodeEntered(
    ConnectionCodeEntered event,
    Emitter<ConnectionState> emit,
  ) async {
    final current = state;
    if (current is! ConnectionAwaitingCode) return;
    emit(ConnectionInProgress(current.host));
    try {
      await _confirmPairing(code: event.code);
      _connected(current.host, emit);
    } on Object {
      _fail(emit);
    }
  }

  Future<void> _onConnectionConfirmed(
    ConnectionConfirmed event,
    Emitter<ConnectionState> emit,
  ) async {
    final current = state;
    if (current is! ConnectionAwaitingConfirmation) return;
    try {
      await _confirmPairing();
      _connected(current.host, emit);
    } on Object {
      _fail(emit);
    }
  }

  Future<void> _onDisconnect(
    ConnectionEvent event,
    Emitter<ConnectionState> emit,
  ) async {
    await _disconnectFromHost();
    emit(const ConnectionIdle());
  }

  /// Opens the Bluetooth settings and starts counting afresh, so the hint
  /// goes away once the user has acted on it.
  Future<void> _onBluetoothSettingsRequested(
    BluetoothSettingsRequested event,
    Emitter<ConnectionState> emit,
  ) async {
    _failures = 0;
    emit(const ConnectionIdle());
    await _openBluetoothSettings();
  }

  /// A laptop or TV that found the phone and connected by itself counts as
  /// a connection like any other; one that closes the connection itself
  /// ends it, instead of leaving a remote that no longer reaches anything.
  Future<void> _onIncomingConnectionsWatched(
    IncomingConnectionsWatched event,
    Emitter<ConnectionState> emit,
  ) => Future.wait([
    emit.onEach(
      _watchIncomingConnections(),
      onData: (host) => _connected(host, emit),
    ),
    emit.onEach(
      _watchDroppedConnections(),
      onData: (address) {
        final current = state;
        if (current is ConnectionEstablished &&
            current.host.address == address) {
          emit(ConnectionLost(current.host));
        }
      },
    ),
  ]);
}
