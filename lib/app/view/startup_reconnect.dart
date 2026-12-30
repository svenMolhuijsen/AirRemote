import 'package:air_remote/features/pairing/domain/usecases/pick_reconnect_target.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';

/// Connects once to the device used last, when the app starts and both the
/// settings and the devices are in. Which device, if any, is decided by
/// [PickReconnectTarget].
class StartupReconnect extends StatefulWidget {
  const new({
    required this.child,
    this.pickTarget = const PickReconnectTarget(),
    super.key,
  });

  final Widget child;
  final PickReconnectTarget pickTarget;

  @override
  State<StartupReconnect> createState() => _StartupReconnectState();
}

class _StartupReconnectState extends State<StartupReconnect> {
  bool _done = false;

  void _reconnect() {
    final settings = context.read<SettingsCubit>().state;
    final known = context.read<KnownDevicesCubit>().state;
    if (_done || !settings.loaded || !known.loaded) return;
    _done = true;
    final target = widget.pickTarget(
      autoReconnect: settings.settings.autoReconnect,
      devices: known.devices,
    );
    final connection = context.read<ConnectionBloc>();
    if (target != null && connection.state is ConnectionIdle) {
      connection.add(ConnectionRequested(target));
    }
  }

  @override
  void initState() {
    super.initState();
    // Both may be in already.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reconnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (previous, current) => previous.loaded != current.loaded,
          listener: (_, _) => _reconnect(),
        ),
        BlocListener<KnownDevicesCubit, KnownDevicesState>(
          listenWhen: (previous, current) => previous.loaded != current.loaded,
          listener: (_, _) => _reconnect(),
        ),
      ],
      child: widget.child,
    );
  }
}
