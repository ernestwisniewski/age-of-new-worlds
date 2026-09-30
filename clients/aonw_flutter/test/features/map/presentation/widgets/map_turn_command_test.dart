import 'dart:async';

import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_session_port.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/application/client_settings_store.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../../support/test_map_input_source.dart';

void main() {
  for (final inputMode in ['pointer', 'gamepad']) {
    testWidgets('action cycles production and research using $inputMode', (
      tester,
    ) async {
      final h = _Harness();
      await h.mount(tester);
      expect(h.ready.recipient.turnView.canEndTurn, isTrue);
      expect(find.text('ACTION'), findsOneWidget);
      expect(find.text('END TURN'), findsNothing);
      await h.next(tester, inputMode);
      expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      await h.next(tester, inputMode);
      expect(h.ready.interaction.production?.catalogOpen, isTrue);
      expect(find.byKey(const ValueKey('production-modal')), findsOneWidget);
      expect(h.command.hitTestable(), findsOneWidget);
      final panel = tester.getRect(
        find.byKey(const ValueKey('production-modal')),
      );
      final command = tester.getRect(h.command);
      expect(panel.bottom, lessThan(command.top));
      await h.next(tester, inputMode);
      expect(h.ready.interaction.researchFocused, isTrue);
      expect(h.ready.interaction.production?.catalogOpen, isFalse);
      expect(h.command.hitTestable(), findsOneWidget);
      await h.next(tester, inputMode);
      expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      expect(h.ready.interaction.researchFocused, isFalse);
      expect(h.session.endTurnCalls, 0);
      expect(h.session.unitActionCalls, 0);
      expect(h.session.cityCommandCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('menu jumps directly from production to a chosen unit', (
    tester,
  ) async {
    final h = _Harness();
    await h.mount(tester);
    await h.choose(tester, 1);
    expect(h.ready.interaction.production?.catalogOpen, isTrue);
    expect(h.ready.interaction.selectedUnitId, isNull);
    await h.choose(tester, 0);
    expect(h.ready.interaction.selectedUnitId, 'preview-commander');
    expect(h.ready.interaction.production, isNull);
    expect(h.session.endTurnCalls, 0);
    expect(tester.takeException(), isNull);
  });

  for (final index in [0, 1]) {
    testWidgets('required research menu switches to target $index after ACK', (
      tester,
    ) async {
      final h = _Harness(requiredResearch: true);
      await h.mount(tester);
      expect(find.byKey(const ValueKey('close-research')), findsOneWidget);
      await h.startChoice(tester, index);
      expect(h.session.researchCancellationCalls, 1);
      expect(find.byKey(const ValueKey('close-research')), findsOneWidget);
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(h.ready.interaction.production, isNull);
      h.acceptResearch();
      await tester.pumpAndSettle();
      expect(h.ready.recipient.pendingAction, isNull);
      expect(find.byKey(const ValueKey('close-research')), findsNothing);
      if (index == 0) {
        expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      } else {
        expect(h.ready.interaction.production?.catalogOpen, isTrue);
        expect(find.byKey(const ValueKey('production-modal')), findsOneWidget);
      }
      expect(h.session.researchCancellationCalls, 1);
      expect(h.session.endTurnCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('delayed unit focus centers after production owner closes', (
    tester,
  ) async {
    final h = _Harness(delayReachable: true);
    await h.mount(tester);
    await h.choose(tester, 1);
    h.game.mapCamera.centerOnHex((col: 0, row: 0));
    final unitCenter = h.game.mapCamera.debugTransform!.worldCenter;
    h.game.mapCamera.centerOnHex((col: 6, row: 2));
    await h.startChoice(tester, 0);
    expect(h.ready.interaction.selectedUnitId, 'preview-commander');
    expect(h.ready.interaction.production, isNull);
    expect(h.delayedMovement!.calls, 1);
    expect(h.game.mapCamera.debugTransform!.worldCenter, isNot(unitCenter));
    h.delayedMovement!.reply.complete(testReachableView());
    await tester.pumpAndSettle();
    expect(h.game.mapCamera.debugTransform!.worldCenter, unitCenter);
    expect(h.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cover and return invalidates a delayed unit camera focus', (
    tester,
  ) async {
    final h = _Harness(delayReachable: true);
    await h.mount(tester);
    await h.choose(tester, 1);
    h.game.mapCamera.centerOnHex((col: 6, row: 2));
    final farCenter = h.game.mapCamera.debugTransform!.worldCenter;
    await h.startChoice(tester, 0);
    final navigator = Navigator.of(tester.element(find.byType(MapScreen)));
    unawaited(
      navigator.push<void>(
        MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Cover'))),
      ),
    );
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    h.game.mapCamera.centerOnHex((col: 6, row: 2));
    expect(h.game.mapCamera.debugTransform!.worldCenter, farCenter);
    h.delayedMovement!.reply.complete(testReachableView());
    await tester.pumpAndSettle();
    expect(h.ready.interaction.selectedUnitId, 'preview-commander');
    expect(h.game.mapCamera.debugTransform!.worldCenter, farCenter);
    expect(h.delayedMovement!.calls, 1);
    expect(tester.takeException(), isNull);
  });
}

final class _Harness {
  _Harness({bool delayReachable = false, bool requiredResearch = false}) {
    final scene = testMapScene(
      cols: delayReachable ? 10 : 3,
      rows: delayReachable ? 6 : 2,
      units: [testVisibleUnit()],
      cities: [testCityView()],
      pendingAction: requiredResearch
          ? const PendingResearchSelectionView()
          : null,
    );
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(revision: requiredResearch ? 1 : 0),
      cityInspection: testCityInspectionView(),
      unitActionOptionsResult: testUnitActionOptions(
        stamp: testSessionStamp(revision: requiredResearch ? 1 : 0),
      ),
    );
    delayedMovement = delayReachable ? _DelayedReachableSession(session) : null;
    session.pendingTurnActionsResult = PendingTurnActionsView(
      stamp: scene.player.stamp,
      actorPlayerId: scene.player.actorPlayerId,
      canActivate: true,
      actions: const [
        PendingUnitTurnActionView(
          unitId: 'preview-commander',
          coordinate: (col: 0, row: 0),
        ),
        PendingCityProductionTurnActionView(
          cityId: 'preview-city',
          coordinate: (col: 1, row: 1),
        ),
        PendingResearchTurnActionView(),
      ],
    );
    if (requiredResearch) {
      final actions = session.pendingTurnActionsResult!.actions;
      session.pendingTurnActionsHandler = (revision) async =>
          PendingTurnActionsView(
            stamp: testSessionStamp(revision: revision),
            actorPlayerId: scene.player.actorPlayerId,
            canActivate: true,
            actions: actions,
          );
      session.researchCancellationHandler = (_) => researchReply.future;
    }
    controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        session,
        movement: delayedMovement,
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
  late final _DelayedReachableSession? delayedMovement;
  final researchReply = Completer<ResearchCommandResultView>();
  final game = AonwFlameGame();
  final routes = RouteObserver<ModalRoute<void>>();
  final input = TestMapInputSource();
  final settings = ClientSettingsController(store: _Settings());
  GameSessionReady get ready => controller.state as GameSessionReady;
  Finder get command => find.byKey(const ValueKey('end-turn'));

  void acceptResearch() => researchReply.complete(
    ResearchCommandResultView.accepted(
      player: PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit()],
        cities: [testCityView()],
      ),
    ),
  );

  Future<void> mount(WidgetTester tester) async {
    addTearDown(controller.dispose);
    addTearDown(input.close);
    addTearDown(settings.dispose);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await settings.load();
    await tester.pumpWidget(
      ClientSettingsScope(
        controller: settings,
        child: LocalizedTestApp(
          navigatorObservers: [routes],
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: MapScreen(
                controller: controller,
                inputSource: input,
                flameGameFactory: () => game,
                routeObserver: routes,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester, String mode) async {
    if (mode == 'pointer') {
      expect(command.hitTestable(), findsOneWidget);
      await tester.tap(command);
    } else {
      input.addContinuous(const MapGamepadInput(focusNext: true));
      await tester.pump(const Duration(milliseconds: 100));
      input.addContinuous(MapGamepadInput.idle);
    }
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, int index) async {
    await startChoice(tester, index);
    await tester.pumpAndSettle();
  }

  Future<void> startChoice(WidgetTester tester, int index) async {
    final menu = find.byKey(const ValueKey('turn-action-menu'));
    expect(menu.hitTestable(), findsOneWidget);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(('turn-action-menu-item', index))));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final class _DelayedReachableSession implements MovementSessionPort {
  _DelayedReachableSession(this.delegate);
  final FakeGameSession delegate;
  final reply = Completer<ReachableView>();
  var calls = 0;

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) {
    calls += 1;
    return reply.future;
  }

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) => delegate.routePlan(
    expectedRevision: expectedRevision,
    unitId: unitId,
    target: target,
  );

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) => delegate.moveUnit(
    expectedRevision: expectedRevision,
    unitId: unitId,
    target: target,
  );
}

final class _Settings implements ClientSettingsStore {
  @override
  Future<ClientSettings> load() async => ClientSettings.defaults.copyWith(
    automation: const ClientAutomationSettings(advanceActions: false),
  );
  @override
  Future<void> save(ClientSettings settings) async {}
}
