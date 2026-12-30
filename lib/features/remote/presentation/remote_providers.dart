import 'dart:async';

import 'package:air_remote/features/remote/domain/repositories/motion_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/remote_input_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_apps_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/tv_typing_repository.dart';
import 'package:air_remote/features/remote/domain/repositories/voice_repository.dart';
import 'package:air_remote/features/remote/domain/usecases/open_tv_app.dart';
import 'package:air_remote/features/remote/domain/usecases/send_gamepad_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_keyboard_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_media_input.dart';
import 'package:air_remote/features/remote/domain/usecases/send_pointer_input.dart';
import 'package:air_remote/features/remote/domain/usecases/talk_to_tv.dart';
import 'package:air_remote/features/remote/domain/usecases/watch_gyroscope.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_apps_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_typing_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/voice_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The remote feature's cubits: the open mode and one per kind of input,
/// built from the input and motion repositories above it.
class RemoteProviders extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final input = context.read<RemoteInputRepository>();
    final motion = context.read<MotionRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RemoteModeCubit()),
        BlocProvider(
          create: (context) =>
              TvTypingCubit(repository: context.read<TvTypingRepository>()),
        ),
        BlocProvider(
          create: (context) =>
              VoiceCubit(talk: TalkToTv(context.read<VoiceRepository>())),
        ),
        BlocProvider(
          create: (context) {
            final cubit = TvAppsCubit(
              repository: context.read<TvAppsRepository>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) => PointerCubit(
            sendPointerInput: SendPointerInput(input),
            watchGyroscope: WatchGyroscope(motion),
          ),
        ),
        BlocProvider(
          create: (_) =>
              GamepadCubit(sendGamepadInput: SendGamepadInput(input)),
        ),
        BlocProvider(
          create: (_) =>
              KeyboardCubit(sendKeyboardInput: SendKeyboardInput(input)),
        ),
        BlocProvider(
          create: (_) => MediaCubit(
            sendMediaInput: SendMediaInput(input),
            openTvApp: OpenTvApp(input),
          ),
        ),
        BlocProvider(
          create: (_) => SeekCubit(sendMediaInput: SendMediaInput(input)),
        ),
      ],
      child: child,
    );
  }
}
