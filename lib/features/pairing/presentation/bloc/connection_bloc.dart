import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/domain/usecases/connect_to_host.dart';
import 'package:air_remote/features/pairing/domain/usecases/disconnect_from_host.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'connection_event.dart';
part 'connection_state.dart';

class ConnectionBloc extends Bloc<ConnectionEvent, ConnectionState> {
  new({required this._connectToHost, required this._disconnectFromHost})
    : super(const ConnectionIdle()) {
    on<ConnectionRequested>(_onConnectionRequested);
    on<DisconnectionRequested>(_onDisconnectionRequested);
  }

  final ConnectToHost _connectToHost;
  final DisconnectFromHost _disconnectFromHost;

  Future<void> _onConnectionRequested(
    ConnectionRequested event,
    Emitter<ConnectionState> emit,
  ) async {
    emit(ConnectionInProgress(event.host));
    try {
      await _connectToHost(event.host);
      emit(ConnectionEstablished(event.host));
    } on Object {
      emit(const ConnectionFailed());
    }
  }

  Future<void> _onDisconnectionRequested(
    DisconnectionRequested event,
    Emitter<ConnectionState> emit,
  ) async {
    await _disconnectFromHost();
    emit(const ConnectionIdle());
  }
}
