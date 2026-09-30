import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_session_port.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/application/client_settings_store.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  testWidgets('research 2 to 1 keeps the command and pulses after closing', (
    tester,
  ) async {
    final h = _Harness();
    await h.mount(tester);
    final key = _commandKey(tester);
    final element = tester.element(find.byKey(key));
    expect(h.ready.interaction.researchFocused, isFalse);
    expect(find.byKey(const ValueKey('close-research')), findsOneWidget);
    expect(h.ready.turnAction.pendingWork.view!.actions, hasLength(2));

    await h.selectResearch(tester);
    expect(h.ready.recipient.stamp.revision, 1);
    expect(h.ready.turnAction.pendingWork.view!.actions, hasLength(1));
    expect(find.byKey(const ValueKey('close-research')), findsNothing);
    expect(_commandKey(tester), same(key));
    expect(tester.element(find.byKey(key)), same(element));
    expect(_command.hitTestable(), findsOneWidget);
    final before = _border(tester);
    await tester.pump(const Duration(milliseconds: 240));
    expect(_border(tester).shouldRepaint(before), isTrue);

    await tester.tap(_command);
    await tester.pump(const Duration(milliseconds: 100));
    final stopped = _border(tester);
    await tester.pump(const Duration(milliseconds: 240));
    expect(_border(tester).shouldRepaint(stopped), isFalse);
    expect(h.session.endTurnCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a fresh session resets command history for the same actor/turn',
    (tester) async {
      final h = _Harness();
      await h.mount(tester);
      final previousKey = _commandKey(tester);
      final previousSession = h.controller.clientSessionIdentity!.instance;
      await h.selectResearch(tester);
      await h.controller.load();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        h.controller.clientSessionIdentity!.instance,
        isNot(previousSession),
      );
      expect(h.ready.recipient.actorPlayerId, 'preview-player');
      expect(h.ready.recipient.turn, 1);
      expect(_commandKey(tester), isNot(previousKey));
      final before = _border(tester);
      await tester.pump(const Duration(milliseconds: 240));
      expect(_border(tester).shouldRepaint(before), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('production owns one command when research is also required', (
    tester,
  ) async {
    final h = _Harness();
    await h.mount(tester);
    h.controller.selectCity('preview-city');
    await tester.pumpAndSettle();
    h.controller.setProductionCatalogOpen(true);
    await tester.pumpAndSettle();
    expect(
      h.ready.recipient.pendingAction,
      isA<PendingResearchSelectionView>(),
    );
    expect(find.byKey(const ValueKey('production-modal')), findsOneWidget);
    expect(find.byType(TurnPresentationOverlays), findsOneWidget);
    expect(_command.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Finder get _command => find.byKey(const ValueKey('end-turn'));

Key _commandKey(WidgetTester tester) => tester
    .widget<TurnPresentationOverlays>(find.byType(TurnPresentationOverlays))
    .commandActionKey!;

CustomPainter _border(WidgetTester tester) => tester
    .widget<CustomPaint>(
      find.ancestor(of: _command, matching: find.byType(CustomPaint)).first,
    )
    .foregroundPainter!;

final class _Harness {
  _Harness() {
    final scene = testMapScene(
      units: [testVisibleUnit()],
      cities: [testCityView()],
      pendingAction: const PendingResearchSelectionView(),
    );
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(revision: 1),
      unitActionOptionsResult: testUnitActionOptions(
        stamp: testSessionStamp(revision: 1),
      ),
      cityInspection: testCityInspectionView(),
      researchResult: ResearchCommandResultView.accepted(
        player: PlayerMapView.preview(
          actorPlayerId: scene.player.actorPlayerId,
          stamp: testSessionStamp(revision: 1),
          turn: 1,
          pendingAction: null,
          units: scene.player.units,
          cities: scene.player.cities,
        ),
      ),
    );
    session.pendingTurnActionsHandler = (revision) async =>
        PendingTurnActionsView(
          stamp: testSessionStamp(revision: revision),
          actorPlayerId: scene.player.actorPlayerId,
          canActivate: true,
          actions: [
            const PendingUnitTurnActionView(
              unitId: 'preview-commander',
              coordinate: (col: 0, row: 0),
            ),
            if (revision == 0) const PendingResearchTurnActionView(),
          ],
        );
    controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        session,
        activity: FakeActivitySession(player: scene.player)
          ..onHistory = (revision, _, category) async => ActivityHistoryView(
            stamp: testSessionStamp(revision: revision),
            recipientPlayerId: scene.player.actorPlayerId,
            currentTurn: 1,
            startedAtRevision: 0,
            truncated: false,
            category: category,
            nextBeforeSequence: null,
            entries: const [],
          ),
      ),
    );
  }

  late final FakeGameSession session;
  late final MapPresentationController controller;
  final game = AonwFlameGame();
  AonwFlameGame gameFactory() => game;
  final animations = ValueNotifier(false);
  final settings = ClientSettingsController(store: _Settings());

  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> mount(WidgetTester tester) async {
    addTearDown(controller.dispose);
    addTearDown(animations.dispose);
    addTearDown(settings.dispose);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await settings.load();
    await tester.pumpWidget(
      ClientSettingsScope(
        controller: settings,
        child: LocalizedTestApp(
          home: ValueListenableBuilder<bool>(
            valueListenable: animations,
            builder: (context, enabled, _) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: !enabled),
              child: MapScreen(
                controller: controller,
                flameGameFactory: gameFactory,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> selectResearch(WidgetTester tester) async {
    final select = find.byKey(
      const ValueKey(('select-technology', 'agriculture')),
    );
    await tester.ensureVisible(select);
    await tester.pumpAndSettle();
    animations.value = true;
    await tester.pump();
    await tester.tap(select);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final class _Settings implements ClientSettingsStore {
  @override
  Future<ClientSettings> load() async => ClientSettings.defaults.copyWith(
    automation: const ClientAutomationSettings(advanceActions: false),
    showUnitIdleAnimations: false,
    smoothCameraMovement: false,
  );

  @override
  Future<void> save(ClientSettings settings) async {}
}
