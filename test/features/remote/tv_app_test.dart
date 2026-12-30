import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a known package gets its deep link', () {
    expect(TvApp.fromPackage('com.netflix.ninja'), TvApp.netflix);
    expect(TvApp.netflix.viaStore, isFalse);
  });

  test('another package opens through its store page', () {
    final app = TvApp.fromPackage('nl.uitzendinggemist.tv');
    expect(app.name, 'Uitzendinggemist');
    expect(app.link, 'market://details?id=nl.uitzendinggemist.tv');
    expect(app.viaStore, isTrue);
  });

  test('a package of filler words keeps itself as the name', () {
    expect(TvApp.nameOf('tv.android'), 'Tv.android');
    expect(TvApp.nameOf('com.plexapp.android'), 'Plexapp');
  });
}
