part of 'connection_bloc.dart';

sealed class ConnectionEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class ConnectionRequested extends ConnectionEvent {
  const new(this.host);

  final HostDevice host;

  @override
  List<Object?> get props => [host];
}

class DisconnectionRequested extends ConnectionEvent {
  const new();
}
