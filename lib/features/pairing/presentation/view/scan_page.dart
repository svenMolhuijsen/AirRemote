import 'dart:async';

import 'package:air_remote/core/ui/appear.dart';
import 'package:air_remote/features/pairing/domain/entities/host_device.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/visibility_cubit.dart';
import 'package:air_remote/features/pairing/presentation/view/find_me_section.dart';
import 'package:air_remote/features/pairing/presentation/view/host_icon.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_radar.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Looks for laptops and TVs nearby while it is open. A device that is
/// already paired connects without a code.
class ScanPage extends StatefulWidget {
  const new({super.key});

  static Route<void> route() =>
      UnaPageRoute<void>(builder: (_) => const ScanPage());

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  late final HostScanCubit _scan;
  late final VisibilityCubit _visibility;

  @override
  void initState() {
    super.initState();
    _scan = context.read<HostScanCubit>();
    _visibility = context.read<VisibilityCubit>();
    unawaited(_scan.startScan());
  }

  @override
  void dispose() {
    unawaited(_scan.stopScan());
    _visibility.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final scan = context.watch<HostScanCubit>().state;

    // A laptop that found the phone connects by itself: back to the start
    // page, which follows the connection.
    return BlocListener<ConnectionBloc, ConnectionState>(
      listenWhen: (_, current) => current is ConnectionEstablished,
      listener: (context, _) => Navigator.of(context).maybePop(),
      child: UnaScaffold(
        appBar: UnaAppBar(title: Text(l10n.pairingTitle)),
        body: UnaPageContainer(
          scrollable: true,
          child: UnaColumn(
            gap: GapSize.md,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.pairingDescription, style: theme.textTheme.muted),
              if (scan is HostScanFailure)
                Text(l10n.scanFailed)
              else ...[
                // Discovery keeps running while this page is open, so the radar
                // stays, also once devices turn up.
                ScanRadar(label: l10n.scanning),
                if (scan case HostScanSuccess(:final hosts))
                  for (final host in hosts)
                    // Each device arrives once, when it is first found.
                    Appear(
                      key: ValueKey(host.address),
                      child: _HostCard(host: host),
                    ),
              ],
              Text(l10n.scanHint, style: theme.textTheme.muted),
              const FindMeSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  const new({required this.host});

  final HostDevice host;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = UnaTheme.of(context).colorScheme;
    // The same row as in the settings: an icon tile, the name with a
    // quieter line under it, and the action behind.
    return UnaCard(
      style: const UnaCardTheme(padding: EdgeInsets.all(8)),
      child: UnaListTile(
        // Paired devices in the success colours; new ones in the accent.
        leading: UnaIconTile(
          size: 44,
          iconSize: 22,
          backgroundColor: host.paired ? scheme.successMuted : null,
          foregroundColor: host.paired ? scheme.success : null,
          icon: PhosphorIcon(hostIcon(host)),
        ),
        title: Text(host.name),
        subtitle: Text(host.paired ? l10n.paired : host.address),
        trailing: UnaButton(
          size: UnaButtonSize.sm,
          onPressed: () {
            Haptics.impact(context);
            final connection = context.read<ConnectionBloc>();
            // Back to the start page, which follows the connection.
            Navigator.of(context).pop();
            connection.add(ConnectionRequested(host));
          },
          child: Text(l10n.connect),
        ),
      ),
    );
  }
}
