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

class ConnectionAwaitingConfirmation extends ConnectionState {
  const new({required this.host, required this.code});

  final HostDevice host;
  final String code;

  @override
  List<Object?> get props => [host, code];
}

/// The host shows a code the user has to type in.
class ConnectionAwaitingCode extends ConnectionState {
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

/// The host closed a working connection by itself.
class ConnectionLost extends ConnectionState {
  const new(this.host);

  final HostDevice host;

  @override
  List<Object?> get props => [host];
}

class ConnectionFailed extends ConnectionState {
  const new({this.failures = 1, this.timedOut = false});

  /// The failed attempts in a row, since the last connection.
  final int failures;

  /// Whether the host did not answer in time, rather than refusing.
  final bool timedOut;

  /// After this many failures in a row the app suggests switching
  /// Bluetooth off and on.
  static const helpAfter = 3;

  /// Whether to suggest switching Bluetooth off and on.
  bool get needsHelp => failures >= helpAfter;

  @override
  List<Object?> get props => [failures, timedOut];
}
