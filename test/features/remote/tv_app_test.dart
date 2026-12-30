import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/presentation/widgets/tv_apps_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';

void main() {
  test('the offered apps each open through their own deep link', () {
    expect(TvApp.known, hasLength(5));
    expect(TvApp.known.map((app) => app.package).toSet(), hasLength(5));
    for (final app in TvApp.known) {
      expect(app.link, isNot(startsWith('market://')));
    }
  });

  test('an app without a brand mark gets a plain app icon', () {
    const other = TvApp(name: 'Other', package: 'x.other', link: 'x://');
    expect(tvAppIcon(other), PhosphorIconsRegular.appWindow);
    expect(tvAppIcon(TvApp.youtube), PhosphorIconsRegular.youtubeLogo);
  });
}
