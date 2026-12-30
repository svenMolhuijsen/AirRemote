import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:equatable/equatable.dart';

/// Light, dark, or following the phone.
enum Appearance { system, light, dark }

/// The choices a user makes once and expects to find again next time.
class AppSettings extends Equatable {
  const new({
    this.appearance = Appearance.system,
    this.haptics = true,
    this.autoReconnect = true,
    this.sensitivity = 0.5,
    this.gyroEnabled = true,
    this.lastHost,
    this.hiddenModes = const {},
  });

  final Appearance appearance;

  /// Whether the app ticks under the finger.
  final bool haptics;

  /// Whether the app connects to [lastHost] by itself when it starts.
  final bool autoReconnect;

  /// The mouse speed, for the trackpad and the gyro.
  final double sensitivity;

  /// Whether the mouse moves with the phone.
  final bool gyroEnabled;

  /// The device the app was last connected to.
  final HostDevice? lastHost;

  /// The tabs the user put away. At least one mode always stays.
  final Set<RemoteMode> hiddenModes;

  /// The tabs to show, in tab order.
  List<RemoteMode> get visibleModes => [
    for (final mode in RemoteMode.values)
      if (!hiddenModes.contains(mode)) mode,
  ];

  /// [mode] when it is shown, else the first tab that is.
  RemoteMode visibleOr(RemoteMode mode) =>
      hiddenModes.contains(mode) ? visibleModes.first : mode;

  AppSettings copyWith({
    Appearance? appearance,
    bool? haptics,
    bool? autoReconnect,
    double? sensitivity,
    bool? gyroEnabled,
    HostDevice? lastHost,
    Set<RemoteMode>? hiddenModes,
  }) => AppSettings(
    appearance: appearance ?? this.appearance,
    haptics: haptics ?? this.haptics,
    autoReconnect: autoReconnect ?? this.autoReconnect,
    sensitivity: sensitivity ?? this.sensitivity,
    gyroEnabled: gyroEnabled ?? this.gyroEnabled,
    lastHost: lastHost ?? this.lastHost,
    hiddenModes: hiddenModes ?? this.hiddenModes,
  );

  @override
  List<Object?> get props => [
    appearance,
    haptics,
    autoReconnect,
    sensitivity,
    gyroEnabled,
    lastHost,
    hiddenModes,
  ];
}
