import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/gyro_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/keyboard_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/trackpad_panel.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class RemotePage extends StatelessWidget {
  const new({required this.hostName, super.key});

  final String hostName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mode = context.watch<RemoteModeCubit>().state;

    // The gamepad is landscape and full screen; the mode switch stays.
    final gamepad = mode == RemoteMode.gamepad;

    return UnaScaffold(
      appBar: gamepad
          ? null
          : UnaAppBar(
              title: Text(hostName),
              automaticallyImplyLeading: false,
              actions: [
                UnaIconButton.ghost(
                  icon: const Icon(PhosphorIconsRegular.power),
                  semanticLabel: l10n.disconnect,
                  onPressed: () => context.read<ConnectionBloc>().add(
                    const DisconnectionRequested(),
                  ),
                ),
              ],
            ),
      body: UnaPageContainer(
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UnaSegmentedControl<RemoteMode>(
              expands: true,
              value: mode,
              onChanged: (mode) {
                Haptics.selection(context);
                context.read<RemoteModeCubit>().select(mode);
              },
              segments: [
                UnaSegment(
                  value: RemoteMode.trackpad,
                  icon: const Icon(PhosphorIconsRegular.hand),
                  semanticLabel: l10n.modeTrackpad,
                ),
                UnaSegment(
                  value: RemoteMode.gyro,
                  icon: const Icon(PhosphorIconsRegular.compass),
                  semanticLabel: l10n.modeGyro,
                ),
                UnaSegment(
                  value: RemoteMode.gamepad,
                  icon: const Icon(PhosphorIconsRegular.gameController),
                  semanticLabel: l10n.modeGamepad,
                ),
                UnaSegment(
                  value: RemoteMode.keyboard,
                  icon: const Icon(PhosphorIconsRegular.keyboard),
                  semanticLabel: l10n.modeKeyboard,
                ),
              ],
            ),
            Expanded(
              // Slides in from the side of the chosen tab.
              child: ContentSwitch(
                value: mode.index,
                child: switch (mode) {
                  RemoteMode.trackpad => const TrackpadPanel(),
                  RemoteMode.gyro => const GyroPanel(),
                  RemoteMode.gamepad => const GamepadPanel(),
                  RemoteMode.keyboard => const KeyboardPanel(),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
