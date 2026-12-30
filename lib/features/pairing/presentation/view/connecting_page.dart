import 'package:air_remote/core/ui/appear.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_radar.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

class ConnectingPage extends StatelessWidget {
  const new({required this.hostName, super.key});

  final String hostName;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaScaffold(
      body: Center(
        child: UnaColumn(
          gap: GapSize.md,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The same rings as while searching, now around Bluetooth.
            ScanRadar(
              label: context.l10n.connecting,
              centre: const Icon(PhosphorIconsRegular.bluetooth),
            ),
            Appear(child: Text(hostName, style: theme.textTheme.large)),
          ],
        ),
      ),
    );
  }
}
