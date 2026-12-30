import 'package:air_remote/core/haptics/crisp.dart';
import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:una/una.dart';

/// Streaming apps a tap opens on the TV, in one wrapping row.
class TvAppStrip extends StatelessWidget {
  const new({super.key});

  static const Map<TvApp, IconData> icons = {
    TvApp.youtube: PhosphorIconsBold.youtubeLogo,
    TvApp.netflix: PhosphorIconsBold.filmStrip,
    TvApp.primeVideo: PhosphorIconsBold.playCircle,
    TvApp.disneyPlus: PhosphorIconsBold.sparkle,
    TvApp.spotify: PhosphorIconsBold.spotifyLogo,
  };

  /// App names are brands: the same in every language.
  static const Map<TvApp, String> names = {
    TvApp.youtube: 'YouTube',
    TvApp.netflix: 'Netflix',
    TvApp.primeVideo: 'Prime Video',
    TvApp.disneyPlus: 'Disney+',
    TvApp.spotify: 'Spotify',
  };

  @override
  Widget build(BuildContext context) {
    final media = context.read<MediaCubit>();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final app in TvApp.values)
          UnaButton.outline(
            size: UnaButtonSize.sm,
            leading: Icon(icons[app]),
            onPressed: withTap(context, () => media.openApp(app)),
            child: Text(names[app]!),
          ),
      ],
    );
  }
}
