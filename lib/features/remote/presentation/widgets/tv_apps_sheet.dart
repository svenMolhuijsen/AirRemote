import 'dart:async';

import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_apps_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Shows the apps to open on the TV in a sheet, and opens the one picked.
Future<void> showTvApps(BuildContext context) async {
  final l10n = context.l10n;
  final media = context.read<MediaCubit>();
  final apps = context.read<TvAppsCubit>().state;
  final picked = await showUnaActionSheet<TvApp>(
    context: context,
    title: Text(l10n.tvAppsTitle),
    message: Text(l10n.tvAppsHint),
    actions: [
      for (final app in apps)
        UnaActionSheetAction(
          value: app,
          icon: PhosphorIcon(tvAppIcon(app)),
          label: Text(app.viaStore ? l10n.tvAppViaStore(app.name) : app.name),
        ),
    ],
  );
  if (picked != null) media.openApp(picked);
}

/// The icon for [app]: a brand mark where there is one.
IconData tvAppIcon(TvApp app) => switch (app) {
  TvApp.youtube => PhosphorIconsRegular.youtubeLogo,
  TvApp.netflix => PhosphorIconsRegular.filmStrip,
  TvApp.primeVideo => PhosphorIconsRegular.playCircle,
  TvApp.disneyPlus => PhosphorIconsRegular.sparkle,
  TvApp.spotify => PhosphorIconsRegular.spotifyLogo,
  _ => PhosphorIconsRegular.appWindow,
};

/// The remote's Apps button.
class TvAppsButton extends StatelessWidget {
  const new({required this.child, super.key});

  /// The button to show, given the tap that opens the sheet.
  final Widget Function(VoidCallback open) child;

  @override
  Widget build(BuildContext context) =>
      child(() => unawaited(showTvApps(context)));
}
