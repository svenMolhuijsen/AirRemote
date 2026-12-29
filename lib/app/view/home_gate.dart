import 'dart:async';

import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/view/confirm_pairing_page.dart';
import 'package:air_remote/features/pairing/presentation/view/connecting_page.dart';
import 'package:air_remote/features/pairing/presentation/view/scan_page.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';

/// Chooses the screen that matches the connection state.
class HomeGate extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConnectionBloc, ConnectionState>(
      listenWhen: (_, current) => current is ConnectionEstablished,
      listener: (context, _) => unawaited(HapticPatterns.connected(context)),
      builder: (context, state) => switch (state) {
        ConnectionIdle() || ConnectionFailed() => const ScanPage(),
        ConnectionInProgress(:final host) => ConnectingPage(
          hostName: host.name,
        ),
        ConnectionAwaitingConfirmation(:final host, :final code) =>
          ConfirmPairingPage(hostName: host.name, code: code),
        ConnectionEstablished(:final host) => RemotePage(hostName: host.name),
      },
    );
  }
}
