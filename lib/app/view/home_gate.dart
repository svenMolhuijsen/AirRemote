import 'dart:async';

import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/core/ui/carousel_switcher.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/view/confirm_pairing_page.dart';
import 'package:air_remote/features/pairing/presentation/view/connecting_page.dart';
import 'package:air_remote/features/pairing/presentation/view/enter_code_page.dart';
import 'package:air_remote/features/pairing/presentation/view/home_page.dart';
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
      // One smooth slide forward through scan, connect, confirm and remote,
      // and back again on disconnect.
      builder: (context, state) => CarouselSwitcher(
        index: _step(state),
        child: switch (state) {
          ConnectionIdle() ||
          ConnectionFailed() ||
          ConnectionLost() => const HomePage(),
          ConnectionInProgress(:final host) => ConnectingPage(
            hostName: host.name,
          ),
          ConnectionAwaitingConfirmation(:final host, :final code) =>
            ConfirmPairingPage(hostName: host.name, code: code),
          ConnectionAwaitingCode(:final host) => EnterCodePage(
            hostName: host.name,
          ),
          ConnectionEstablished(:final host) => RemotePage(
            hostName: host.name,
            link: host.link,
          ),
        },
      ),
    );
  }

  static int _step(ConnectionState state) => switch (state) {
    ConnectionIdle() || ConnectionFailed() || ConnectionLost() => 0,
    ConnectionInProgress() => 1,
    ConnectionAwaitingConfirmation() || ConnectionAwaitingCode() => 2,
    ConnectionEstablished() => 3,
  };
}
