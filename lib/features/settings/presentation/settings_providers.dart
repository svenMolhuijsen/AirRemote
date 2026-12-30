import 'dart:async';

import 'package:air_remote/features/settings/domain/repositories/settings_repository.dart';
import 'package:air_remote/features/settings/domain/usecases/load_settings.dart';
import 'package:air_remote/features/settings/domain/usecases/save_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The settings cubit, loaded from the settings repository above it.
class SettingsProviders extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsRepository>();
    return BlocProvider(
      create: (_) {
        final cubit = SettingsCubit(
          loadSettings: LoadSettings(settings),
          saveSettings: SaveSettings(settings),
        );
        unawaited(cubit.load());
        return cubit;
      },
      child: child,
    );
  }
}
