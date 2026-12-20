import 'dart:async';

import 'package:aonw_flutter/features/audio/application/game_audio_port.dart';
import 'package:aonw_flutter/features/audio/presentation/game_audio_host.dart';
import 'package:aonw_flutter/features/audio/presentation/game_audio_scope.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'first tap starts audio with current settings and plays its cue',
    (tester) async {
      final settings = ClientSettingsController.ephemeral();
      addTearDown(settings.dispose);
      final audio = _Audio();
      late GameAudioSession session;
      await tester.pumpWidget(
        GameAudioHost(
          audio: audio,
          settings: settings,
          settingsReady: Future.value(),
          waitForInteraction: true,
          child: Builder(
            builder: (context) {
              session = GameAudioScope.maybeOf(context)!;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => session.play(GameSoundCue.menuClick),
              );
            },
          ),
        ),
      );
      await tester.pump();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      await mouse.moveTo(const Offset(100, 100));
      await mouse.removePointer();
      final release = session.acquireMap();
      await settings.update(
        ClientSettings.defaults.copyWith(
          audio: const ClientAudioSettings(musicEnabled: false),
        ),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      session.play(GameSoundCue.attack);
      expect(audio.configurations, isEmpty);
      expect(audio.cues, isEmpty);

      await tester.tapAt(const Offset(50, 50));
      expect(audio.configurations.single, (
        settings.settings.audio,
        true,
        true,
      ));
      expect(audio.cues, [GameSoundCue.menuClick]);
      await tester.tapAt(const Offset(50, 50));
      final releaseOverlay = session.acquireMap();
      releaseOverlay();
      expect(audio.configurations, hasLength(1));
      expect(audio.cues, [GameSoundCue.menuClick, GameSoundCue.menuClick]);
      release();
      expect(audio.configurations.last.$3, isFalse);
    },
  );

  testWidgets('first key unlocks audio before the focused control handles it', (
    tester,
  ) async {
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    final audio = _Audio();
    await tester.pumpWidget(
      GameAudioHost(
        audio: audio,
        settings: settings,
        settingsReady: Future.value(),
        waitForInteraction: true,
        child: MaterialApp(
          home: Focus(
            autofocus: true,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) {
                GameAudioScope.maybeOf(
                  node.context!,
                )!.play(GameSoundCue.menuClick);
              }
              return KeyEventResult.handled;
            },
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(audio.configurations, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(audio.configurations.single, (settings.settings.audio, true, false));
    expect(audio.cues, [GameSoundCue.menuClick]);
  });

  testWidgets('remembers input while waiting for persisted settings', (
    tester,
  ) async {
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    final audio = _Audio();
    final ready = Completer<void>();
    await tester.pumpWidget(
      GameAudioHost(
        audio: audio,
        settings: settings,
        settingsReady: ready.future,
        waitForInteraction: true,
        child: const SizedBox.expand(),
      ),
    );
    await tester.tapAt(const Offset(50, 50));
    expect(audio.configurations, isEmpty);
    ready.complete();
    await tester.pump();
    expect(audio.configurations.single, (settings.settings.audio, true, false));
  });

  testWidgets(
    'waits for stored settings and follows map ownership and lifecycle',
    (tester) async {
      final settings = ClientSettingsController.ephemeral();
      addTearDown(settings.dispose);
      await settings.update(
        ClientSettings.defaults.copyWith(
          audio: const ClientAudioSettings(musicEnabled: false),
        ),
      );
      final ready = Completer<void>();
      final audio = _Audio();
      final navigator = GlobalKey<NavigatorState>();
      late GameAudioSession session;
      await tester.pumpWidget(
        GameAudioHost(
          audio: audio,
          settings: settings,
          settingsReady: ready.future,
          waitForInteraction: false,
          child: MaterialApp(
            navigatorKey: navigator,
            home: Builder(
              builder: (context) {
                session = GameAudioScope.maybeOf(context)!;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      expect(audio.configurations, isEmpty);
      session.play(GameSoundCue.menuClick);
      expect(audio.cues, isEmpty);
      ready.complete();
      await tester.pump();
      expect(audio.configurations.single, (
        settings.settings.audio,
        true,
        false,
      ));
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const GameAudioMap(child: SizedBox.shrink()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(audio.configurations.last.$3, isTrue);
      final release = session.acquireMap();
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(audio.configurations.last.$3, isTrue);
      release();
      release();
      expect(audio.configurations.last.$3, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(audio.configurations.last.$2, isFalse);
      session.play(GameSoundCue.attack);
      expect(audio.cues, isEmpty);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      session.play(GameSoundCue.menuBack);
      expect(audio.cues, [GameSoundCue.menuBack]);
      await settings.update(
        ClientSettings.defaults.copyWith(
          audio: const ClientAudioSettings(natureVolume: 0.7),
        ),
      );
      expect(audio.configurations.last.$1.natureVolume, 0.7);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(audio.disposals, 1);
    },
  );

  testWidgets('finishes disposal before handing audio to a replacement', (
    tester,
  ) async {
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    final disposal = Completer<void>();
    final first = _Audio()..disposal = disposal.future;
    final second = _Audio();
    final ready = Future<void>.value();
    Widget host(_Audio audio) => GameAudioHost(
      audio: audio,
      settings: settings,
      settingsReady: ready,
      waitForInteraction: false,
      child: const GameAudioMap(child: SizedBox.shrink()),
    );
    await tester.pumpWidget(host(first));
    await tester.pump();
    expect(first.configurations.single.$3, isTrue);
    await tester.pumpWidget(host(second));
    expect(first.disposals, 1);
    expect(second.configurations, isEmpty);
    disposal.complete();
    await tester.pump();
    expect(second.configurations.single.$3, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(second.disposals, 1);
  });

  testWidgets('unmount during settings load never starts audio afterwards', (
    tester,
  ) async {
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    final ready = Completer<void>();
    final audio = _Audio();
    await tester.pumpWidget(
      GameAudioHost(
        audio: audio,
        settings: settings,
        settingsReady: ready.future,
        child: const SizedBox.shrink(),
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    ready.complete();
    await tester.pump();
    expect(audio.configurations, isEmpty);
    expect(audio.disposals, 1);
  });
}

final class _Audio implements GameAudioPort {
  final configurations = <(ClientAudioSettings, bool, bool)>[];
  final cues = <GameSoundCue>[];
  int disposals = 0;
  Future<void>? disposal;

  @override
  Future<void> configure(
    ClientAudioSettings settings, {
    required bool active,
    required bool mapActive,
  }) async => configurations.add((settings, active, mapActive));

  @override
  Future<void> play(GameSoundCue cue) async => cues.add(cue);

  @override
  Future<void> dispose() async {
    disposals++;
    await disposal;
  }
}
