import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/presentation/cubit/paired_hosts_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/host_icon.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class PairedLaptopsPage extends StatelessWidget {
  const new({super.key});

  static Route<void> route() =>
      UnaPageRoute<void>(builder: (_) => const PairedLaptopsPage());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final hosts = context.watch<PairedHostsCubit>().state;
    final settings = context.watch<SettingsCubit>().state;

    return UnaScaffold(
      appBar: UnaAppBar(title: Text(l10n.laptopsTitle)),
      body: UnaPageContainer(
        scrollable: true,
        child: UnaColumn(
          gap: GapSize.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hosts.isEmpty)
              Text(l10n.noPairedLaptops, style: theme.textTheme.muted)
            else
              for (final HostDevice host in hosts)
                UnaCard(
                  leading: Icon(hostIcon(host)),
                  title: Text(host.name),
                  description: Text(host.address),
                ),
            UnaButton.outline(
              expands: true,
              leading: const Icon(PhosphorIconsRegular.plus),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.pairNewLaptop),
            ),
            Text(l10n.behaviour, style: theme.textTheme.large),
            UnaSwitch(
              value: settings.autoReconnect,
              onChanged: (value) =>
                  context.read<SettingsCubit>().setAutoReconnect(value: value),
              controlAffinity: ControlAffinity.trailing,
              label: Text(l10n.autoReconnect),
            ),
          ],
        ),
      ),
    );
  }
}
