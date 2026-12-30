import 'dart:async';

import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';

/// Where one feature's state feeds another: a connection is remembered and
/// opens the right mode, and the settings reach the mouse and the tabs.
///
/// Wiring only: each decision lives in a cubit or a use case.
class AppWiring extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ConnectionBloc, ConnectionState>(
          listenWhen: (_, current) => current is ConnectionEstablished,
          listener: (context, state) {
            final host = (state as ConnectionEstablished).host;
            context.read<KnownDevicesCubit>().remember(host);
            context.read<RemoteModeCubit>().startFor(
              host.kind,
              context.read<SettingsCubit>().state.settings.visibleModes,
            );
          },
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (previous, current) =>
              previous.settings.sensitivity != current.settings.sensitivity ||
              previous.settings.gyroEnabled != current.settings.gyroEnabled ||
              previous.loaded != current.loaded,
          listener: (context, state) => unawaited(
            context.read<PointerCubit>().applySettings(
              sensitivity: state.settings.sensitivity,
              gyroEnabled: state.settings.gyroEnabled,
            ),
          ),
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (previous, current) =>
              previous.settings.hiddenModes != current.settings.hiddenModes,
          listener: (context, state) => context
              .read<RemoteModeCubit>()
              .keepVisible(state.settings.visibleModes),
        ),
      ],
      child: child,
    );
  }
}
