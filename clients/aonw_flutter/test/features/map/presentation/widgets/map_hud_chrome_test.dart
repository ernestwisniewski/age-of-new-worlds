import 'package:aonw_flutter/features/audio/presentation/game_audio_host.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_options_glyph.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../../support/recording_game_audio.dart';

void main() {
  for (final size in [const Size(320, 680), const Size(667, 375)]) {
    testWidgets('open map panels own taps over the HUD at $size', (
      tester,
    ) async {
      final session = FakeGameSession.success(testMapScene(cols: 7, rows: 7));
      final controller = MapPresentationController(
        capabilities: testGameSessionCapabilities(session),
      );
      addTearDown(controller.dispose);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LocalizedTestApp(
          home: MediaQuery(
            data: MediaQueryData(size: size, disableAnimations: true),
            child: MapScreen(controller: controller, onReturnToMenu: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Finder key(String name) => find.byKey(ValueKey(name));
      final roster = key('open-players');
      if (size.width < 620) expect(roster.hitTestable(), findsOneWidget);
      for (final panel in ['objectives', 'research', 'empire', 'activity']) {
        await tester.tap(key('open-$panel'));
        await tester.pumpAndSettle();
        final close = key('close-$panel');
        expect(close.hitTestable(), findsOneWidget, reason: panel);
        if (panel == 'research') {
          final bounds = tester.getRect(key('research-panel'));
          for (final action in ['objectives', 'empire', 'activity']) {
            final trigger = key('open-$action');
            if (bounds.contains(tester.getCenter(trigger))) {
              expect(trigger.hitTestable(), findsNothing, reason: action);
            }
          }
        }
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(close, findsNothing);
        if (size.width < 620) expect(roster.hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('enables only available map view mode transitions', (
    tester,
  ) async {
    var transitions = 0;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MapViewModeToggle(
            value: MapViewMode.tile,
            allowGraphicMode: false,
            onChanged: (_) => transitions += 1,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Graphic'));
    expect(transitions, 0);

    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MapViewModeToggle(
            value: MapViewMode.tile,
            allowGraphicMode: true,
            onChanged: (_) => transitions += 1,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Graphic'));
    expect(transitions, 1);
  });

  testWidgets('keeps every gameplay HUD control reachable on a narrow screen', (
    tester,
  ) async {
    final session = FakeGameSession.success(testMapScene(cols: 7, rows: 7));
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session),
    );
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      LocalizedTestApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: MapScreen(controller: controller, onOpenSettings: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.select((col: 6, row: 6));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('turn-hud')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-settings')), findsOneWidget);
    expect(tester.getSize(find.byType(MapOptionsGlyph)), const Size.square(25));
    expect(find.byKey(const ValueKey('map-view-mode-toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('save-game')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-research')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-diplomacy')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-objectives')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-empire')), findsOneWidget);
    expect(find.byKey(const ValueKey('open-activity')), findsOneWidget);
    expect(find.byKey(const ValueKey('map-selection-panel')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('resource-turn'))).height,
      44,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('end-turn'))).width,
      closeTo(136 * 1.3, 0.01),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('open-settings'))),
      const Offset(8, 86),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('open-objectives'))),
      const Offset(8, 152),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('open-research'))),
      const Offset(8, 204),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('open-diplomacy'))),
      const Offset(8, 256),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('open-activity'))),
      const Offset(8, 360),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('save-game'))),
      const Offset(8, 412),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('map-view-mode-toggle'))),
      const Offset(8, 464),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the left-side gameplay panels mutually exclusive', (
    tester,
  ) async {
    final audio = RecordingGameAudio();
    final settings = ClientSettingsController.ephemeral();
    final settingsReady = Future<void>.value();
    addTearDown(settings.dispose);
    final session = FakeGameSession.success(testMapScene(cols: 7, rows: 7));
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session),
    );
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(1000, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Widget app(Locale locale) => GameAudioHost(
      settings: settings,
      settingsReady: settingsReady,
      audio: audio,
      child: LocalizedTestApp(
        home: MapScreen(controller: controller),
        locale: locale,
      ),
    );
    await tester.pumpWidget(app(const Locale('en')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-objectives')));
    await tester.pump();
    expect(find.byKey(const ValueKey('close-objectives')), findsOneWidget);
    expect(audio.cues, [GameSoundCue.uiPanelOpen]);
    await tester.pumpWidget(app(const Locale('pl')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('close-objectives')), findsOneWidget);
    expect(audio.cues, [GameSoundCue.uiPanelOpen]);

    await tester.tap(find.byKey(const ValueKey('open-research')));
    await tester.pump();
    expect(find.byKey(const ValueKey('close-objectives')), findsNothing);
    expect(find.byKey(const ValueKey('close-research')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open-diplomacy')));
    await tester.pump();
    expect(find.byKey(const ValueKey('close-research')), findsNothing);
    expect(find.byKey(const ValueKey('close-diplomacy')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open-diplomacy')));
    await tester.pump();
    expect(find.byKey(const ValueKey('close-diplomacy')), findsNothing);
    expect(audio.cues, [
      GameSoundCue.uiPanelOpen,
      GameSoundCue.technology,
      GameSoundCue.uiPanelClose,
      GameSoundCue.uiPanelClose,
    ]);
    audio.cues.clear();
    await tester.tap(find.byKey(const ValueKey('open-diplomacy')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('close-diplomacy')));
    await tester.pump();
    expect(audio.cues, [GameSoundCue.uiPanelOpen, GameSoundCue.uiPanelClose]);
    expect(tester.takeException(), isNull);
  });
}
