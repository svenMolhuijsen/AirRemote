import 'package:air_remote/features/remote/domain/entities/pointer_sensitivity.dart';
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
    this.sensitivity = PointerSensitivity.standard,
    this.gyroEnabled = true,
    this.hiddenModes = const {},
  });

  final Appearance appearance;

  /// Whether the app ticks under the finger.
  final bool haptics;

  /// Whether the app connects to the last used device when it starts.
  final bool autoReconnect;

  /// The mouse speed, for the trackpad and the gyro.
  final double sensitivity;

  /// Whether the mouse moves with the phone.
  final bool gyroEnabled;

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
    Set<RemoteMode>? hiddenModes,
  }) => AppSettings(
    appearance: appearance ?? this.appearance,
    haptics: haptics ?? this.haptics,
    autoReconnect: autoReconnect ?? this.autoReconnect,
    sensitivity: sensitivity ?? this.sensitivity,
    gyroEnabled: gyroEnabled ?? this.gyroEnabled,
    hiddenModes: hiddenModes ?? this.hiddenModes,
  );

  @override
  List<Object?> get props => [
    appearance,
    haptics,
    autoReconnect,
    sensitivity,
    gyroEnabled,
    hiddenModes,
  ];
}
