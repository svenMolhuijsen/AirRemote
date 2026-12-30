import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The TV shows a six-character code; the user types it here. The code is
/// sent as soon as the last slot is filled.
class EnterCodePage extends StatelessWidget {
  const new({required this.hostName, super.key});

  final String hostName;

  /// The length of the code a Google TV shows.
  static const length = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ConnectionBloc>();

    Widget group() => const UnaOtpFieldGroup(
      children: [UnaOtpFieldSlot(), UnaOtpFieldSlot(), UnaOtpFieldSlot()],
    );

    return UnaScaffold(
      appBar: UnaAppBar(
        title: Text(l10n.enterCodeTitle),
        automaticallyImplyLeading: false,
      ),
      body: UnaPageContainer(
        child: UnaColumn(
          gap: GapSize.lg,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UnaCard(
              title: Text(hostName),
              description: Text(l10n.enterCodeInstruction),
              child: Center(
                child: UnaOtpField(
                  maxLength: length,
                  // The TV's code is hexadecimal: digits and A-F.
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                    _UpperCase(),
                  ],
                  onCompleted: (code) {
                    Haptics.impact(context);
                    bloc.add(ConnectionCodeEntered(code));
                  },
                  children: [group(), group()],
                ),
              ),
            ),
            UnaButton.outline(
              expands: true,
              onPressed: withTap(
                context,
                () => bloc.add(const ConnectionCancelled()),
              ),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
