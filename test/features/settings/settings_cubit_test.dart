import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  blocTest<SettingsCubit, SettingsState>(
    'toggles auto-reconnect',
    build: SettingsCubit.new,
    act: (cubit) => cubit.setAutoReconnect(value: false),
    expect: () => const [SettingsState(autoReconnect: false)],
  );

  test('copyWith keeps values that are not passed', () {
    expect(const SettingsState().copyWith(), const SettingsState());
  });
}
