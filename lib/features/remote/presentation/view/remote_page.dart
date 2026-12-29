import 'package:air_remote/core/ui/carousel_switcher.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/gamepad_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/keyboard_panel.dart';
import 'package:air_remote/features/remote/presentation/widgets/pointer_panel.dart';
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

    return UnaScaffold(
      appBar: UnaAppBar(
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
      // Una's floating bar: a glass pill whose indicator glides to the
      // chosen mode.
      bottomNavigationBar: UnaBottomNavigationBar(
        floating: true,
        showLabels: true,
        selectedIndex: mode.index,
        onDestinationSelected: (index) {
          Haptics.selection(context);
          context.read<RemoteModeCubit>().select(RemoteMode.values[index]);
        },
        destinations: [
          UnaNavigationDestination(
            icon: const PhosphorIcon(PhosphorIconsRegular.cursor),
            selectedIcon: const PhosphorIcon(PhosphorIconsFill.cursor),
            label: l10n.modePointer,
          ),
          UnaNavigationDestination(
            icon: const PhosphorIcon(PhosphorIconsRegular.gameController),
            selectedIcon: const PhosphorIcon(PhosphorIconsFill.gameController),
            label: l10n.modeGamepad,
          ),
          UnaNavigationDestination(
            icon: const PhosphorIcon(PhosphorIconsRegular.keyboard),
            selectedIcon: const PhosphorIcon(PhosphorIconsFill.keyboard),
            label: l10n.modeKeyboard,
          ),
        ],
      ),
      body: UnaPageContainer(
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              // Slides like a carousel, in the order of the tabs.
              child: CarouselSwitcher(
                index: mode.index,
                child: switch (mode) {
                  RemoteMode.pointer => const PointerPanel(),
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
