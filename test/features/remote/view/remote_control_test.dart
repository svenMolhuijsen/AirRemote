import 'dart:async';

import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/remote/domain/entities/keyboard.dart';
import 'package:air_remote/features/remote/domain/entities/media_key.dart';
import 'package:air_remote/features/remote/domain/entities/remote_mode.dart';
import 'package:air_remote/features/remote/domain/entities/tv_app.dart';
import 'package:air_remote/features/remote/presentation/cubit/seek_cubit.dart';
import 'package:air_remote/features/remote/presentation/cubit/voice_cubit.dart';
import 'package:air_remote/features/remote/presentation/view/remote_page.dart';
import 'package:air_remote/features/settings/domain/entities/app_settings.dart';
import 'package:air_remote/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:una/una.dart';

import '../../../helpers/helpers.dart';

void main() {
  late Mocks mocks;

  setUpAll(() {
    registerFallbackValue(SpecialKey.enter);
    registerFallbackValue(MediaKey.mute);
    registerFallbackValue(SeekDirection.forward);
  });

  setUp(() => mocks = Mocks());

  Future<void> pumpRemote(WidgetTester tester) {
    when(() => mocks.mode.state).thenReturn(RemoteMode.remote);
    return tester.pumpScreen(mocks, const RemotePage(hostName: 'Lappy'));
  }

  testWidgets('the D-pad, OK and Back send keys', (tester) async {
    await pumpRemote(tester);
    await tester.tap(find.byIcon(PhosphorIconsBold.caretUp));
    await tester.tap(find.byIcon(PhosphorIconsBold.caretDown));
    await tester.tap(find.byIcon(PhosphorIconsBold.caretLeft));
    await tester.tap(find.byIcon(PhosphorIconsBold.caretRight));
    await tester.tap(find.text('OK'));
    await tester.tap(find.byIcon(PhosphorIconsBold.arrowUUpLeft));
    // Arrows repeat while held; OK and Back fire once on release.
    for (final key in [
      SpecialKey.arrowUp,
      SpecialKey.arrowDown,
      SpecialKey.arrowLeft,
      SpecialKey.arrowRight,
    ]) {
      final onRepeat =
          verify(
                () => mocks.keyboard.holdKey(
                  key,
                  onRepeat: captureAny(named: 'onRepeat'),
                ),
              ).captured.single
              as void Function();
      // Each repeat ticks under the finger; it must not throw.
      onRepeat();
    }
    verify(mocks.keyboard.releaseKey).called(4);
    for (final key in [SpecialKey.enter, SpecialKey.escape]) {
      verify(() => mocks.keyboard.pressKey(key)).called(1);
    }
  });

  testWidgets('the media keys send consumer controls', (tester) async {
    await pumpRemote(tester);
    final keys = {
      PhosphorIconsFill.playPause: MediaKey.playPause,
      PhosphorIconsBold.speakerSlash: MediaKey.mute,
      PhosphorIconsBold.house: MediaKey.home,
      PhosphorIconsBold.power: MediaKey.power,
      PhosphorIconsBold.arrowSquareIn: MediaKey.input,
      PhosphorIconsBold.microphone: MediaKey.search,
      PhosphorIconsBold.magnifyingGlass: MediaKey.search,
      PhosphorIconsBold.listBullets: MediaKey.guide,
      PhosphorIconsBold.gear: MediaKey.settings,
    };
    for (final MapEntry(key: icon, value: key) in keys.entries) {
      await tester.tap(find.byIcon(icon));
      verify(() => mocks.media.press(key)).called(1);
    }
  });

  testWidgets('a cancelled touch sends nothing', (tester) async {
    await pumpRemote(tester);
    final touch = await tester.startGesture(
      tester.getCenter(find.byIcon(PhosphorIconsFill.playPause)),
    );
    await touch.cancel();
    await tester.pump();
    verifyNever(() => mocks.media.press(any<MediaKey>()));
  });

  testWidgets('volume repeats while held and stops on release', (tester) async {
    await pumpRemote(tester);
    final up = await tester.startGesture(
      tester.getCenter(find.byIcon(PhosphorIconsBold.plus)),
    );
    verify(() => mocks.media.hold(MediaKey.volumeUp)).called(1);
    await up.up();
    verify(mocks.media.release).called(1);

    final down = await tester.startGesture(
      tester.getCenter(find.byIcon(PhosphorIconsBold.minus)),
    );
    verify(() => mocks.media.hold(MediaKey.volumeDown)).called(1);
    await down.cancel();
    verify(mocks.media.release).called(1);
    verifyNever(() => mocks.media.press(any<MediaKey>()));
  });

  testWidgets('channel repeats while held, under its CH label', (tester) async {
    await pumpRemote(tester);
    expect(find.text('CH'), findsOneWidget);
    for (final (icon, key) in [
      (PhosphorIconsBold.caretDoubleUp, MediaKey.channelUp),
      (PhosphorIconsBold.caretDoubleDown, MediaKey.channelDown),
    ]) {
      final finger = await tester.startGesture(
        tester.getCenter(find.byIcon(icon)),
      );
      verify(() => mocks.media.hold(key)).called(1);
      await finger.up();
      verify(mocks.media.release).called(1);
    }
  });

  testWidgets('the seek keys spool while held', (tester) async {
    await pumpRemote(tester);
    final forward = await tester.startGesture(
      tester.getCenter(find.byIcon(PhosphorIconsFill.fastForward)),
    );
    verify(() => mocks.seek.start(SeekDirection.forward)).called(1);
    await forward.up();
    verify(mocks.seek.end).called(1);

    final back = await tester.startGesture(
      tester.getCenter(find.byIcon(PhosphorIconsFill.rewind)),
    );
    verify(() => mocks.seek.start(SeekDirection.back)).called(1);
    await back.cancel();
    verify(mocks.seek.end).called(1);
  });

  testWidgets('a Google TV gets apps and talk; Bluetooth hosts do not', (
    tester,
  ) async {
    await pumpRemote(tester);
    expect(find.text('YouTube'), findsNothing);
    // A fresh page, as the app shows one per connection.
    await tester.pumpWidget(const SizedBox());
    when(() => mocks.mode.state).thenReturn(RemoteMode.remote);
    await tester.pumpScreen(
      mocks,
      const RemotePage(hostName: 'TV', link: HostLink.wifi),
    );
    // The Apps button opens a sheet with the built-in apps only.
    await tester.tap(find.byIcon(PhosphorIconsBold.squaresFour));
    await tester.pumpAndSettle();
    for (final app in TvApp.known) {
      expect(find.text(app.name), findsOneWidget);
    }
    expect(find.textContaining('Play Store'), findsNothing);
    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    verify(() => mocks.media.openApp(TvApp.netflix)).called(1);

    // Holding the mic talks to the TV; letting go sends it.
    final mic = await tester.startGesture(
      tester.getCenter(find.byIcon(PhosphorIconsBold.microphone)),
    );
    verify(mocks.voice.hold).called(1);
    await mic.up();
    verify(mocks.voice.release).called(1);
  });

  for (final (state, text) in [
    (VoiceState.denied, 'Microphone not allowed'),
    (VoiceState.unavailable, 'No voice search on this TV'),
  ]) {
    testWidgets('the mic says when ${state.name}', (tester) async {
      when(() => mocks.mode.state).thenReturn(RemoteMode.remote);
      when(() => mocks.voice.state).thenReturn(state);
      await tester.pumpScreen(
        mocks,
        const RemotePage(hostName: 'TV', link: HostLink.wifi),
      );
      expect(find.text(text), findsOneWidget);
    });
  }

  testWidgets('the TV keyboard opens the keyboard tab, and back', (
    tester,
  ) async {
    registerFallbackValue(RemoteMode.remote);
    final typing = StreamController<bool>();
    addTearDown(typing.close);
    whenListen(
      mocks.mode,
      const Stream<RemoteMode>.empty(),
      initialState: RemoteMode.remote,
    );
    whenListen(mocks.typing, typing.stream, initialState: false);
    when(() => mocks.mode.state).thenReturn(RemoteMode.remote);
    await tester.pumpScreen(
      mocks,
      const RemotePage(hostName: 'TV', link: HostLink.wifi),
    );
    typing.add(true);
    await tester.pump();
    verify(() => mocks.mode.select(RemoteMode.keyboard)).called(1);

    // Already on the keyboard: no second switch.
    when(() => mocks.mode.state).thenReturn(RemoteMode.keyboard);
    typing.add(true);
    await tester.pump();
    verifyNever(() => mocks.mode.select(RemoteMode.keyboard));

    typing.add(false);
    await tester.pump();
    verify(() => mocks.mode.select(RemoteMode.remote)).called(1);

    // Closing again without an automatic switch does nothing.
    typing.add(false);
    await tester.pump();
    verifyNever(() => mocks.mode.select(any()));
  });

  testWidgets('no keyboard tab: the TV keyboard changes nothing', (
    tester,
  ) async {
    when(() => mocks.settings.state).thenReturn(
      const SettingsState(
        settings: AppSettings(hiddenModes: {RemoteMode.keyboard}),
      ),
    );
    registerFallbackValue(RemoteMode.remote);
    whenListen(mocks.typing, Stream.value(true), initialState: false);
    whenListen(
      mocks.mode,
      const Stream<RemoteMode>.empty(),
      initialState: RemoteMode.remote,
    );
    await tester.pumpScreen(
      mocks,
      const RemotePage(hostName: 'TV', link: HostLink.wifi),
    );
    await tester.pump();
    verifyNever(() => mocks.mode.select(any()));
  });
}
