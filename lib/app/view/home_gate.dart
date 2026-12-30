import 'dart:async';

import 'package:air_remote/core/haptics/haptic_patterns.dart';
import 'package:air_remote/core/ui/carousel_switcher.dart';
import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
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
      builder: (context, state) => PopScope(
        // While connecting, back (the button or the swipe) cancels and goes
        // to the start page instead of closing the app.
        canPop: _step(state) != 1 && _step(state) != 2,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            context.read<ConnectionBloc>().add(const ConnectionCancelled());
          }
        },
        child: CarouselSwitcher(
          index: _step(state),
          child: switch (state) {
            ConnectionIdle() ||
            ConnectionFailed() ||
            ConnectionLost() => const HomePage(),
            ConnectionInProgress(:final host) => ConnectingPage(
              hostName: context.read<KnownDevicesCubit>().state.nameOf(host),
            ),
            ConnectionAwaitingConfirmation(:final host, :final code) =>
              ConfirmPairingPage(
                hostName: context.read<KnownDevicesCubit>().state.nameOf(host),
                code: code,
              ),
            ConnectionAwaitingCode(:final host) => EnterCodePage(
              hostName: context.read<KnownDevicesCubit>().state.nameOf(host),
            ),
            ConnectionEstablished(:final host) => RemotePage(
              hostName: context.read<KnownDevicesCubit>().state.nameOf(host),
              link: host.link,
            ),
          },
        ),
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
