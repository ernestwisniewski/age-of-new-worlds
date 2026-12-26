import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
import 'package:aonw_flutter/features/onboarding/presentation/first_turn_guide_overlay.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import '../../diplomacy/presentation/diplomacy_fixture.dart';
import '../../map/presentation/widgets/map_handoff_gamepad_fixture.dart';
import '../../players/presentation/player_test_fixture.dart';

part 'first_turn_movement_tip_tests.dart';

void main() {
  group('first movement tip', _movementTipTests);

  testWidgets('a minimized notice moves into hints when settings are ready', (
    tester,
  ) async {
    final player = PlayerMapView.preview(
      actorPlayerId: 'player-1',
      stamp: testSessionStamp(),
      turn: 7,
      pendingAction: null,
      units: [],
      diplomacy: testDiplomacyView(),
    );
    final session = FakeGameSession.success(testMapScene().withPlayer(player));
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session),
      guideStore: _Store(),
    );
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      LocalizedTestApp(
        home: ClientSettingsScope(
          controller: settings,
          child: Scaffold(
            body: MapScreen(
              controller: controller,
              onReturnToMenu: () {},
              onOpenSettings: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final minimize = find.byKey(const ValueKey('minimize-diplomacy-notice'));
    final restore = find.byKey(const ValueKey('restore-diplomacy-notice'));
    final hints = find.byKey(const ValueKey('open-map-hints'));
    await tester.tap(minimize);
    await tester.pumpAndSettle();
    expect(restore.hitTestable(), findsOneWidget);
    expect(hints, findsNothing);

    await settings.load();
    await tester.pumpAndSettle();
    expect(restore, findsNothing);
    expect(tester.widget<AonwHudIconButton>(hints).badgeLabel, '1');
    await tester.tap(hints);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey(('map-hint', 'diplomacy'))));
    await tester.pumpAndSettle();
    expect(minimize.hitTestable(), findsOneWidget);
    expect(restore, findsNothing);
    expect(tester.widget<AonwHudIconButton>(hints).badgeLabel, isNull);
    expect(session.diplomacyCommandCalls, 0);
  });

  testWidgets('hints and player avatars stay tappable after rotation', (
    tester,
  ) async {
    final scene = testMapScene().withPlayer(playersFixture(count: 4));
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(FakeGameSession.success(scene)),
      guideStore: _Store(),
    );
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await settings.load();
    tester.view.physicalSize = const Size(402, 714);
    await tester.pumpWidget(
      LocalizedTestApp(
        home: ClientSettingsScope(
          controller: settings,
          child: MapScreen(
            controller: controller,
            onReturnToMenu: () {},
            onOpenSettings: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hints = find.byKey(const ValueKey('open-map-hints'));
    final rival = find.byKey(const ValueKey('player-avatar-two'));
    expect(hints.hitTestable(), findsOneWidget);
    final actor =
        (controller.state as GameSessionReady).recipient.actorPlayerId;
    final players = find.byKey(const ValueKey('open-players'));
    expect(players.hitTestable(), findsOneWidget);
    expect(rival, findsNothing);
    await tester.tap(players);
    await tester.pumpAndSettle();
    expect(rival.hitTestable(), findsOneWidget);
    await tester.tap(rival);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('player-details-two')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('close-player-details')));
    await tester.pumpAndSettle();
    expect(players.hitTestable(), findsOneWidget);
    for (final status in [
      FirstTurnGuideStatus.minimized,
      FirstTurnGuideStatus.completed,
      FirstTurnGuideStatus.disabled,
    ]) {
      controller.firstTurnGuide!.update(
        actor,
        FirstTurnGuideProgress(status: status),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<AonwHudIconButton>(hints).badgeLabel, isNull);
    }
    tester.view.physicalSize = const Size(750, 338);
    await tester.pumpAndSettle();
    final rect = tester.getRect(hints);
    for (final other in [
      rival,
      for (final action in ['research', 'empire'])
        find.byKey(ValueKey('open-$action')),
    ]) {
      expect(rect.overlaps(tester.getRect(other)), isFalse, reason: '$other');
    }
    await tester.tap(hints);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-hint-panel')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.tap(rival);
    await tester.pumpAndSettle();
    final details = find.byKey(const ValueKey('player-details-two'));
    expect(details, findsOneWidget);
    // The activity shortcut sits behind the leading edge of the title.
    await tester.tapAt(tester.getTopLeft(details) + const Offset(14, 24));
    await tester.pumpAndSettle();
    expect(details, findsOneWidget);
    expect(find.byKey(const ValueKey('close-activity')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'private handoff hides guide and restores only the next recipient',
    (tester) async {
      final h = await HandoffGamepadHarness.mount(tester, guideStore: _Store());
      await _tap(tester, 'restore');
      await _tap(tester, 'next');
      expect(
        h.controller.firstTurnGuide!.progress('player-1').step,
        FirstTurnGuideStep.resources,
      );
      await h.handoff(tester);
      expect(h.ready.localHandoff.blocksGameplay, isTrue);
      expect(_panel, findsNothing);
      expect(
        find.byKey(const ValueKey('restore-first-turn-guide')),
        findsNothing,
      );
      h.controller.confirmLocalHandoff();
      await tester.pumpAndSettle();
      expect(h.ready.recipient.actorPlayerId, 'player-2');
      await _tap(tester, 'restore');
      expect(
        h.controller.firstTurnGuide!.progress('player-2').step,
        FirstTurnGuideStep.selection,
      );
      expect(
        h.controller.firstTurnGuide!.progress('player-1').step,
        FirstTurnGuideStep.resources,
      );
      expect(h.session.endTurnCalls, 1);
    },
  );

  testWidgets('replay exposes no guide even with stored active progress', (
    tester,
  ) async {
    final session = FakeGameSession.success(testMapScene());
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        session,
      ).forViewer(map: session),
      guideStore: _Store(),
    );
    addTearDown(controller.dispose);
    await controller.load();
    await tester.pump();
    controller.firstTurnGuide!.update(
      'preview-player',
      const FirstTurnGuideProgress(step: FirstTurnGuideStep.endTurn),
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: Stack(
            children: [FirstTurnGuideOverlay(controller: controller)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(
      find.byKey(const ValueKey('restore-first-turn-guide')),
      findsNothing,
    );
  });

  testWidgets(
    'explicit help walks through all eight steps without sending orders',
    (tester) async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.controller.load();
      await tester.pumpWidget(h.app());
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      h.controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      await _tap(tester, 'restore');
      expect(_panel, findsOneWidget);
      for (final step in FirstTurnGuideStep.values) {
        expect(h.progress.step, step);
        await _tap(tester, 'next');
      }
      expect(h.progress.status, FirstTurnGuideStatus.completed);
      expect(_panel, findsNothing);
      expect(h.session.endTurnCalls, 0);
      expect(h.session.unitActionCalls, 0);
      expect(h.session.researchCommandCalls, 0);
      await _tap(tester, 'restore');
      expect(h.progress.step, FirstTurnGuideStep.selection);
      await _tap(tester, 'next');
      await _tap(tester, 'previous');
      expect(h.progress.step, FirstTurnGuideStep.selection);
      await _tap(tester, 'skip');
      expect(h.progress.status, FirstTurnGuideStatus.completed);
      await _tap(tester, 'restore');
      await _tap(tester, 'disable');
      expect(h.progress.status, FirstTurnGuideStatus.disabled);
      await _tap(tester, 'restore');
      expect(_panel, findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets(
    'keyboard and gamepad cancel retain step; blocked panels preserve progress',
    (tester) async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      final navigation = MapGamepadNavigation(
        onOwnerChanged: () {},
        returnToMap: () {},
      );
      addTearDown(navigation.dispose);
      await h.controller.load();
      await tester.pumpWidget(h.app(navigation: navigation));
      await tester.pumpAndSettle();
      await _tap(tester, 'restore');
      await _tap(tester, 'next');
      expect(navigation.hasOpenPanel, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      expect(h.progress.step, FirstTurnGuideStep.resources);
      expect(navigation.hasOpenPanel, isFalse);
      await _tap(tester, 'restore');
      expect(navigation.handleCommand(MapInputCommand.cancel), isTrue);
      await tester.pumpAndSettle();
      await _tap(tester, 'restore');
      await tester.pumpWidget(h.app(blocked: true, navigation: navigation));
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      expect(
        find.byKey(const ValueKey('restore-first-turn-guide')),
        findsNothing,
      );
      await tester.pumpWidget(h.app(navigation: navigation));
      await tester.pumpAndSettle();
      expect(_panel, findsOneWidget);
      expect(h.progress.step, FirstTurnGuideStep.resources);
    },
  );

  testWidgets(
    'foreign selection and later turns require explicit help; new session resets',
    (tester) async {
      final h = _Harness(turn: 2);
      addTearDown(h.controller.dispose);
      await h.controller.load();
      await tester.pumpWidget(h.app());
      h.controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      await _tap(tester, 'restore');
      await _tap(tester, 'next');
      await h.controller.load();
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      expect(h.progress.step, FirstTurnGuideStep.selection);
      final foreign = _Harness(foreign: true);
      addTearDown(foreign.controller.dispose);
      await foreign.controller.load();
      await tester.pumpWidget(foreign.app());
      foreign.controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
    },
  );

  testWidgets(
    'real HUD targets follow steps and reopening a route retains progress',
    (tester) async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await tester.binding.setSurfaceSize(const Size(1024, 768));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      Widget map() => LocalizedTestApp(
        home: MapScreen(controller: h.controller, autoLoad: false),
      );
      await h.controller.load();
      await tester.pumpWidget(map());
      await tester.pumpAndSettle();
      h.controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      await _tap(tester, 'restore');
      expect(_panel, findsOneWidget);
      expect(
        find.byKey(const ValueKey('first-turn-guide-highlight')),
        findsOneWidget,
      );
      await _tap(tester, 'next');
      expect(h.progress.step, FirstTurnGuideStep.resources);
      final halo = tester.getRect(
        find.byKey(const ValueKey('first-turn-guide-highlight')),
      );
      final gold = tester.getRect(find.byKey(const ValueKey('resource-gold')));
      expect(halo.overlaps(gold), isTrue);
      await _tap(tester, 'minimize');
      await tester.tap(find.byKey(const ValueKey('open-research')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('restore-first-turn-guide')),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(map());
      await tester.pumpAndSettle();
      await _tap(tester, 'restore');
      expect(h.progress.step, FirstTurnGuideStep.resources);
      expect(h.session.endTurnCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );
}

final _panel = find.byKey(const ValueKey('first-turn-guide-panel'));
Future<void> _tap(WidgetTester tester, String action) async {
  final target = find.byKey(ValueKey('$action-first-turn-guide'));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

final class _Harness {
  _Harness({int turn = 1, bool foreign = false}) {
    final scene = testMapScene(
      units: [
        testVisibleUnit(ownerPlayerId: foreign ? 'other' : 'preview-player'),
      ],
    );
    session = FakeGameSession.success(
      scene.withPlayer(
        PlayerMapView.preview(
          actorPlayerId: 'preview-player',
          stamp: scene.player.stamp,
          turn: turn,
          units: scene.player.units,
          pendingAction: null,
        ),
      ),
      reachableResult: testReachableView(),
    );
    controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session),
      guideStore: _Store(),
    );
  }
  late final FakeGameSession session;
  late final MapPresentationController controller;
  FirstTurnGuideProgress get progress =>
      controller.firstTurnGuide!.progress('preview-player');
  Widget app({bool blocked = false, MapGamepadNavigation? navigation}) {
    Widget body = ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Stack(
        children: [
          FirstTurnGuideOverlay(controller: controller, blocked: blocked),
        ],
      ),
    );
    if (navigation != null) {
      body = MapGamepadNavigationScope(navigation: navigation, child: body);
    }
    return LocalizedTestApp(home: Scaffold(body: body));
  }
}

final class _Store implements FirstTurnGuideStore {
  @override
  Future<Map<String, FirstTurnGuideProgress>> load(String sessionKey) async =>
      {};
  @override
  Future<void> save(
    String sessionKey,
    Map<String, FirstTurnGuideProgress> progress,
  ) async {}
}
