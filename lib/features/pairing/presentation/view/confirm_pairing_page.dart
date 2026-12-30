import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

class ConfirmPairingPage extends StatelessWidget {
  const new({required this.hostName, required this.code, super.key});

  final String hostName;
  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final bloc = context.read<ConnectionBloc>();
    final spaced = '${code.substring(0, 3)} ${code.substring(3)}';

    return UnaScaffold(
      appBar: UnaAppBar(
        title: Text(l10n.confirmTitle),
        automaticallyImplyLeading: false,
      ),
      body: UnaPageContainer(
        child: UnaColumn(
          gap: GapSize.lg,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UnaCard(
              title: Text(hostName),
              description: Text(l10n.confirmInstruction),
              child: Center(
                child: Text(spaced, style: theme.textTheme.h1Large),
              ),
            ),
            UnaRow(
              gap: GapSize.sm,
              children: [
                Expanded(
                  child: UnaButton.outline(
                    expands: true,
                    onPressed: withTap(
                      context,
                      () => bloc.add(const ConnectionCancelled()),
                    ),
                    child: Text(l10n.cancel),
                  ),
                ),
                Expanded(
                  child: UnaButton(
                    expands: true,
                    onPressed: () {
                      Haptics.impact(context);
                      bloc.add(const ConnectionConfirmed());
                    },
                    child: Text(l10n.confirmMatches),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
