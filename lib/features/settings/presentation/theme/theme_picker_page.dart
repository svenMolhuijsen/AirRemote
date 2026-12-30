import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/features/settings/presentation/theme/theme_preview.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Every theme as a live preview, in the brightness the app shows now. A
/// tap switches the whole app at once.
class ThemePickerPage extends StatelessWidget {
  const new({super.key});

  static Route<void> route() =>
      UnaPageRoute<void>(builder: (_) => const ThemePickerPage());

  /// Previews per row.
  static const columns = 2;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state.settings;
    final brightness = switch (settings.appearance) {
      Appearance.light => Brightness.light,
      Appearance.dark => Brightness.dark,
      Appearance.system => MediaQuery.platformBrightnessOf(context),
    };

    return UnaScaffold(
      appBar: UnaAppBar(title: Text(context.l10n.themeTitle)),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: columns,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: .95,
        children: [
          for (final theme in AppTheme.values)
            ThemePreview(
              theme: theme,
              brightness: brightness,
              selected: theme == settings.theme,
              onTap: () {
                Haptics.selection(context);
                context.read<SettingsCubit>().setTheme(theme);
              },
            ),
        ],
      ),
    );
  }
}
