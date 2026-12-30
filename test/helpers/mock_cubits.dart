import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:air_remote/features/pairing/presentation/cubit/host_scan_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/known_devices_cubit.dart';
import 'package:air_remote/features/pairing/presentation/cubit/visibility_cubit.dart';
import 'package:air_remote/features/remote/domain/entities/gamepad.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/presentation/cubit/gamepad_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/keyboard_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/media_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/pointer_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/remote_mode_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_apps_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/tv_typing_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/voice_cubit.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:air_remote/l10n/l10n.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

class MockHostScanCubit extends MockCubit<HostScanState>
    implements HostScanCubit;

class MockKnownDevicesCubit extends MockCubit<KnownDevicesState>
    implements KnownDevicesCubit;

class MockConnectionBloc extends MockBloc<ConnectionEvent, ConnectionState>
    implements ConnectionBloc;

class MockVisibilityCubit extends MockCubit<VisibilityState>
    implements VisibilityCubit;

class MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit;

class MockRemoteModeCubit extends MockCubit<RemoteMode>
    implements RemoteModeCubit;

class MockPointerCubit extends MockCubit<PointerState> implements PointerCubit;

class MockGamepadCubit extends MockCubit<Set<GamepadButton>>
    implements GamepadCubit;

class MockKeyboardCubit extends MockCubit<Set<KeyModifier>>
    implements KeyboardCubit;

class MockMediaCubit extends MockCubit<MediaKey?> implements MediaCubit;

class MockSeekCubit extends MockCubit<SeekState> implements SeekCubit;

class MockTvAppsCubit extends MockCubit<List<TvApp>> implements TvAppsCubit;

class MockVoiceCubit extends MockCubit<VoiceState> implements VoiceCubit;

class MockTvTypingCubit extends MockCubit<bool> implements TvTypingCubit;

/// Every app-level cubit as a mock with a neutral state.
class Mocks {
  new() {
    when(() => scan.state).thenReturn(const HostScanInitial());
    when(scan.startScan).thenAnswer((_) async {});
    when(scan.stopScan).thenAnswer((_) async {});
    when(() => known.state).thenReturn(const KnownDevicesState());
    when(() => connection.state).thenReturn(const ConnectionIdle());
    when(() => visibility.state).thenReturn(const VisibilityState());
    when(visibility.makeVisible).thenAnswer((_) async {});
    when(() => settings.state).thenReturn(const SettingsState());
    when(() => mode.state).thenReturn(RemoteMode.pointer);
    when(() => pointer.state).thenReturn(const PointerState());
    when(() => gamepad.state).thenReturn(const {});
    when(() => keyboard.state).thenReturn(const {});
    when(() => media.state).thenReturn(null);
    when(() => seek.state).thenReturn(const SeekState());
    when(() => apps.state)
        .thenReturn([...TvApp.known, TvApp.fromPackage('com.plexapp.android')]);
    when(() => voice.state).thenReturn(VoiceState.idle);
    when(() => typing.state).thenReturn(false);
    when(voice.hold).thenAnswer((_) async {});
    when(voice.release).thenAnswer((_) async {});
    when(pointer.show).thenAnswer((_) async {});
    when(pointer.hide).thenAnswer((_) async {});
    when(() => pointer.setGyroPaused(paused: any(named: 'paused')))
        .thenAnswer((_) async {});
    when(() => pointer.setGyroEnabled(enabled: any(named: 'enabled')))
        .thenAnswer((_) async {});
  }

  final scan = MockHostScanCubit();
  final known = MockKnownDevicesCubit();
  final connection = MockConnectionBloc();
  final visibility = MockVisibilityCubit();
  final settings = MockSettingsCubit();
  final mode = MockRemoteModeCubit();
  final pointer = MockPointerCubit();
  final gamepad = MockGamepadCubit();
  final keyboard = MockKeyboardCubit();
  final media = MockMediaCubit();
  final seek = MockSeekCubit();
  final apps = MockTvAppsCubit();
  final voice = MockVoiceCubit();
  final typing = MockTvTypingCubit();

  Widget wrap(Widget child) => MultiBlocProvider(
    providers: [
      BlocProvider<HostScanCubit>.value(value: scan),
      BlocProvider<KnownDevicesCubit>.value(value: known),
      BlocProvider<ConnectionBloc>.value(value: connection),
      BlocProvider<VisibilityCubit>.value(value: visibility),
      BlocProvider<SettingsCubit>.value(value: settings),
      BlocProvider<RemoteModeCubit>.value(value: mode),
      BlocProvider<PointerCubit>.value(value: pointer),
      BlocProvider<GamepadCubit>.value(value: gamepad),
      BlocProvider<KeyboardCubit>.value(value: keyboard),
      BlocProvider<MediaCubit>.value(value: media),
      BlocProvider<SeekCubit>.value(value: seek),
      BlocProvider<TvAppsCubit>.value(value: apps),
      BlocProvider<VoiceCubit>.value(value: voice),
      BlocProvider<TvTypingCubit>.value(value: typing),
    ],
    child: child,
  );
}

/// The tab of the mode bar that shows [icon].
Finder modeTab(IconData icon) => find.descendant(
  of: find.byType(UnaTabBar<RemoteMode>),
  matching: find.byIcon(icon),
);

extension PumpScreen on WidgetTester {
  /// Pumps [screen] at phone size with all cubits provided by [mocks].
  Future<void> pumpScreen(
    Mocks mocks,
    Widget screen, {
    UnaThemeData? theme,
  }) async {
    view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(view.reset);
    // Providers sit above the app, as in App, so pushed routes see them.
    await pumpWidget(
      mocks.wrap(
        UnaApp(
          theme: theme ?? UnaThemeData(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await pump();
  }
}
