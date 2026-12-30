import 'dart:async';

import 'package:air_remote/features/remote/presentation/cubit/voice_cubit.dart';
import 'package:air_remote/features/remote/presentation/widgets/remote_control_panel.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Hold to talk to the TV. The button lights up while the TV listens, and a
/// short line under it says why it could not.
class VoiceButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = UnaTheme.of(context);
    final voice = context.read<VoiceCubit>();
    final state = context.watch<VoiceCubit>().state;
    final problem = switch (state) {
      VoiceState.denied => l10n.voiceDenied,
      VoiceState.unavailable => l10n.voiceUnavailable,
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        RemoteButton(
          size: 48,
          primary: state == VoiceState.listening,
          semanticLabel: l10n.voiceHold,
          onHoldStart: () => unawaited(voice.hold()),
          onHoldEnd: () => unawaited(voice.release()),
          child: const Icon(PhosphorIconsBold.microphone, size: 20),
        ),
        if (problem != null)
          SizedBox(
            width: 96,
            child: Text(
              problem,
              textAlign: TextAlign.center,
              style: theme.textTheme.muted.copyWith(fontSize: 10),
            ),
          ),
      ],
    );
  }
}
