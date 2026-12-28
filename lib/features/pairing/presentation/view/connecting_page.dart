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
            const UnaSpinner(size: 28),
            Text(context.l10n.connecting, style: theme.textTheme.large),
            Text(hostName, style: theme.textTheme.muted),
          ],
        ),
      ),
    );
  }
}
