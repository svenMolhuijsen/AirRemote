part of 'connection_bloc.dart';

sealed class ConnectionState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class ConnectionIdle extends ConnectionState {
  const new();
}

class ConnectionInProgress extends ConnectionState {
  const new(this.host);

  final HostDevice host;

  @override
  List<Object?> get props => [host];
}

class ConnectionEstablished extends ConnectionState {
  const new(this.host);

  final HostDevice host;

  @override
  List<Object?> get props => [host];
}

class ConnectionFailed extends ConnectionState {
  const new();
}
