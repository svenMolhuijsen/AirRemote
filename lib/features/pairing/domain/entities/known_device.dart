import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:equatable/equatable.dart';

/// A device the phone was connected to before, shown as a tile on the
/// start page.
class KnownDevice extends Equatable {
  const new({required this.host, required this.lastUsed, this.label});

  final HostDevice host;

  /// When the phone was last connected to it.
  final DateTime lastUsed;

  /// The name the user gave it, if any.
  final String? label;

  /// [label] when there is one, else the clearest name the device gives.
  String get name => label ?? host.title;

  @override
  List<Object?> get props => [host, lastUsed, label];
}
