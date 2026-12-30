import 'package:air_remote/core/googletv/google_tv_link.dart';
import 'package:air_remote/features/remote/data/repositories/tv_apps_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockLink extends Mock implements GoogleTvLink;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('keeps what was seen', () async {
    final repository = TvAppsRepositoryImpl();
    expect(await repository.load(), isEmpty);
    await repository.save(['a', 'b']);
    expect(await TvAppsRepositoryImpl().load(), ['a', 'b']);
  });

  test('apps in front come from the TV link, none without one', () {
    final link = _MockLink();
    when(() => link.foregroundApps).thenAnswer((_) => Stream.value('a'));
    expect(TvAppsRepositoryImpl(link: link).foreground(), emits('a'));
    expect(TvAppsRepositoryImpl().foreground(), emitsDone);
  });
}
