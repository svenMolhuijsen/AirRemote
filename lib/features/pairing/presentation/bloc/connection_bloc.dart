import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/usecases/confirm_pairing.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/request_pairing.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'connection_event.dart';
part 'connection_state.dart';

class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  new({
    required this._requestPairing,
    required this._confirmPairing,
    required this._disconnectFromHost,
  }) : super(const ConnectionIdle()) {
    on<ConnectionRequested>(_onConnectionRequested);
    on<ConnectionConfirmed>(_onConnectionConfirmed);
    on<ConnectionCancelled>(_onDisconnect);
    on<DisconnectionRequested>(_onDisconnect);
  }

  final RequestPairing _requestPairing;
  final ConfirmPairing _confirmPairing;
  final DisconnectFromHost _disconnectFromHost;

  Future<void> _onConnectionRequested(
    ConnectionRequested event,
    Emitter<ConnectionState> emit,
  ) async {
    emit(ConnectionInProgress(event.host));
    try {
      final code = await _requestPairing(event.host);
      if (code != null) {
        emit(ConnectionAwaitingConfirmation(host: event.host, code: code));
        return;
      }
      await _confirmPairing();
      emit(ConnectionEstablished(event.host));
    } on Object {
      emit(const ConnectionFailed());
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
      emit(ConnectionEstablished(current.host));
    } on Object {
      emit(const ConnectionFailed());
    }
  }

  Future<void> _onDisconnect(
    ConnectionEvent event,
    Emitter<ConnectionState> emit,
  ) async {
    await _disconnectFromHost();
    emit(const ConnectionIdle());
  }
}
