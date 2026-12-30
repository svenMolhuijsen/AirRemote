import 'package:equatable/equatable.dart';

/// What the user has to do before a connection can open.
sealed class PairingPrompt extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Nothing: already paired, or the host asks nothing.
class NoPrompt extends PairingPrompt {
  const new();
}

/// The phone and the host show the same code; the user checks they match
/// (Bluetooth).
class CompareCode extends PairingPrompt {
  const new(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

/// The host shows a code the user types into the phone (Google TV).
class EnterCode extends PairingPrompt {
  const new();
}
