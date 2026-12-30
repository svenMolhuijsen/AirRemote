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

class ConnectionConfirmed extends ConnectionEvent {
  const new();
}

/// The user typed the code the host shows.
class ConnectionCodeEntered extends ConnectionEvent {
  const new(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

class ConnectionCancelled extends ConnectionEvent {
  const new();
}

class DisconnectionRequested extends ConnectionEvent {
  const new();
}

/// Start following hosts that connect by themselves; added once at start.
class IncomingConnectionsWatched extends ConnectionEvent {
  const new();
}

/// The user wants to switch Bluetooth off and on after failed attempts.
class BluetoothSettingsRequested extends ConnectionEvent {
  const new();
}
