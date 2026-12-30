import 'package:air_remote/app/view/home_gate.dart';
import 'package:air_remote/app/view/startup_reconnect.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/theme/app_theme_look.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// The app itself: Una's theme in the chosen appearance and haptics, the
/// translations, and the start page.
class AppView extends StatelessWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) =>
          previous.settings.appearance != current.settings.appearance ||
          previous.settings.theme != current.settings.theme ||
          previous.settings.haptics != current.settings.haptics,
      builder: (context, state) {
        final haptics = state.settings.haptics;
        final look = state.settings.theme;
        return UnaApp(
          title: title,
          theme: look.data(Brightness.light, haptics: haptics),
          darkTheme: look.data(Brightness.dark, haptics: haptics),
          themeMode: switch (state.settings.appearance) {
            Appearance.system => UnaThemeMode.system,
            Appearance.light => UnaThemeMode.light,
            Appearance.dark => UnaThemeMode.dark,
          },
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StartupReconnect(child: HomeGate()),
        );
      },
    );
  }
}
