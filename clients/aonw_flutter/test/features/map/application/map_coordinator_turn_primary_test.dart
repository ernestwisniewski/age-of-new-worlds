import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'primary action preserves a move preview and centers its unit',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 0, row: 0));
      await h.select((col: 1, row: 0));
      final interaction = h.ready.interaction;
      expect(interaction.route, isNotNull);
      expect(h.controller.hasPrimaryManualDecision, isTrue);
      final queries = h.session.pendingTurnActionsRevisions.length;
      await h.primary();
      expect(h.ready.interaction, same(interaction));
      expect(h.session.pendingTurnActionsRevisions.length, queries);
      expect(h.focused.single, isA<PendingUnitTurnActionView>());
      expect((h.focused.single as PendingUnitTurnActionView).coordinate, (
        col: 0,
        row: 0,
      ));
      expect(h.session.endTurnCalls, 0);
    },
  );

  test('primary action preserves the worker improvement preview', () async {
    final h = _Harness(worker: true, emptyWork: true);
    addTearDown(h.controller.dispose);
    await h.start();
    await h.select((col: 0, row: 0));
    h.controller.setWorkerActionsOpen(true);
    h.controller.previewWorkerImprovement(
      'preview-commander',
      FieldImprovementKind.farm,
    );
    final worker = h.ready.interaction.worker;
    expect(h.ready.recipient.turnView.canEndTurn, isTrue);
    expect(h.ready.turnAction.pendingWork.view!.actions, isEmpty);
    expect(worker?.previewedImprovement, FieldImprovementKind.farm);
    expect(h.controller.hasPrimaryManualDecision, isTrue);
    await h.primary();
    expect(h.ready.interaction.worker, same(worker));
    expect(h.ready.interaction.selectedUnitId, 'preview-commander');
    expect(h.focused.single, isA<PendingUnitTurnActionView>());
    expect(h.session.workerCommandCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

  test('primary action preserves founding territory choices', () async {
    final h = _Harness();
    addTearDown(h.controller.dispose);
    await h.start();
    await h.select((col: 0, row: 0));
    h.controller.openCityFounding();
    await _settle();
    h.controller.toggleCityFoundingHex((col: 1, row: 0));
    await _settle();
    final city = h.ready.interaction.city;
    expect(city?.foundingSelection, [(col: 1, row: 0)]);
    expect(h.controller.hasPrimaryManualDecision, isTrue);
    await h.primary();
    expect(h.ready.interaction.city, same(city));
    expect(h.focused.single, isA<PendingUnitTurnActionView>());
    expect(h.session.cityCommandCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

  test(
    'primary action centers an engine founding draft without queries',
    () async {
      final h = _Harness(
        founding: CityFoundingDraftView(
          founderUnitId: 'preview-commander',
          center: (col: 0, row: 0),
          controlledHexes: const [(col: 1, row: 0)],
        ),
      );
      addTearDown(h.controller.dispose);
      await h.start();
      final draft = h.ready.recipient.cityFoundingDraft;
      expect(h.controller.hasPrimaryManualDecision, isTrue);
      final queries = h.session.pendingTurnActionsRevisions.length;
      await h.primary();
      expect(h.ready.recipient.cityFoundingDraft, same(draft));
      expect(h.session.pendingTurnActionsRevisions.length, queries);
      expect(h.focused.single, isA<PendingUnitTurnActionView>());
      expect(h.session.cityCommandCalls, 0);
    },
  );

  _projectedDecisionTests();
  _cityPrimaryTests();

  test('direct menu selection may leave a move preview', () async {
    final h = _Harness();
    addTearDown(h.controller.dispose);
    await h.start();
    await h.select((col: 0, row: 0));
    await h.select((col: 1, row: 0));
    expect(h.ready.interaction.route, isNotNull);
    await h.controller.navigateTurnActions(
      step: 1,
      target: const PendingResearchTurnActionView(),
      inputAvailable: () => true,
    );
    expect(h.ready.interaction.route, isNull);
    expect(h.ready.interaction.researchFocused, isTrue);
    expect(h.session.endTurnCalls, 0);
  });
}

void _projectedDecisionTests() {
  final pending = <PendingActionView>[
    const PendingAttackTargetingView(
      unitId: 'preview-commander',
      defender: (col: 2, row: 0),
    ),
    const PendingWorkerActionSelectionView(
      unitId: 'preview-commander',
      improvement: FieldImprovementKind.farm,
    ),
    const PendingMerchantTradeRouteSelectionView(unitId: 'preview-commander'),
    const PendingMerchantMoveToCitySelectionView(unitId: 'preview-commander'),
    const PendingCommanderMergeSelectionView(unitId: 'preview-commander'),
    const PendingCityWorkedHexSelectionView(cityId: 'preview-city'),
    const PendingCityExpansionSelectionView(cityId: 'preview-city'),
  ];
  for (final decision in pending) {
    test('primary action retains projected ${decision.runtimeType}', () async {
      final h = _Harness(pending: decision);
      addTearDown(h.controller.dispose);
      await h.start();
      final interaction = h.ready.interaction;
      expect(h.controller.hasPrimaryManualDecision, isTrue);
      final queries = h.session.pendingTurnActionsRevisions.length;
      await h.primary();
      expect(h.ready.interaction, same(interaction));
      expect(h.ready.recipient.pendingAction, same(decision));
      expect(h.session.pendingTurnActionsRevisions.length, queries);
      expect(h.focused, hasLength(1));
      expect(h.session.cityCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    });
  }
}

void _cityPrimaryTests() {
  test(
    'primary action keeps the worked hex manager and focuses its city',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 1, row: 1));
      h.controller.startCityManagement(CityManagementMode.workedHexes);
      final city = h.ready.interaction.city;
      expect(city?.managementMode, CityManagementMode.workedHexes);
      await h.primary();
      expect(h.ready.interaction.city, same(city));
      expect(h.focused.single, isA<PendingCityProductionTurnActionView>());
      expect(h.session.cityCommandCalls, 0);
    },
  );

  test(
    'primary action closes the saved expansion manager and advances',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 1, row: 1));
      h.controller.startCityManagement(CityManagementMode.expansion);
      expect(
        h.ready.interaction.city?.managementMode,
        CityManagementMode.expansion,
      );
      await h.primary();
      expect(h.ready.interaction.city?.managementMode, isNull);
      expect(h.ready.interaction.researchFocused, isTrue);
      expect(h.focused.single, isA<PendingResearchTurnActionView>());
      expect(h.session.cityCommandCalls, 0);
      expect(h.session.endTurnCalls, 0);
    },
  );

  test(
    'primary action restores closed production from engine pending work',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 1, row: 1));
      expect(h.ready.interaction.production?.catalogOpen, isFalse);
      await h.primary();
      expect(h.ready.interaction.production?.catalogOpen, isTrue);
      expect(h.ready.interaction.researchFocused, isFalse);
      expect(h.focused.single, isA<PendingCityProductionTurnActionView>());
      expect(h.session.endTurnCalls, 0);
    },
  );

  test(
    'primary action advances when production is already open with more work',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 1, row: 1));
      h.controller.setProductionCatalogOpen(true);
      await h.primary();
      expect(h.ready.interaction.production?.catalogOpen, isFalse);
      expect(h.ready.interaction.researchFocused, isTrue);
      expect(h.focused.single, isA<PendingResearchTurnActionView>());
    },
  );

  test(
    'primary action retains production if it is the only engine action',
    () async {
      final h = _Harness(cityOnly: true);
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 1, row: 1));
      h.controller.setProductionCatalogOpen(true);
      await h.primary();
      expect(h.ready.interaction.production?.catalogOpen, isTrue);
      expect(h.focused.single, isA<PendingCityProductionTurnActionView>());
      expect(h.session.endTurnCalls, 0);
    },
  );

  test(
    'primary action advances from research without restoring the old city',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 1, row: 1));
      h.controller.setProductionCatalogOpen(true);
      await h.primary();
      expect(h.ready.interaction.researchFocused, isTrue);
      h.focused.clear();
      await h.primary();
      expect(h.ready.interaction.selectedUnitId, 'preview-commander');
      expect(h.ready.interaction.researchFocused, isFalse);
      expect(h.ready.interaction.production, isNull);
      expect(h.focused.single, isA<PendingUnitTurnActionView>());
      expect(h.session.endTurnCalls, 0);
    },
  );

  test(
    'restoring production cannot focus a camera after input is lost',
    () async {
      final h = _Harness();
      addTearDown(h.controller.dispose);
      await h.start();
      await h.select((col: 1, row: 1));
      var available = true;
      final pending = h.controller.navigateTurnActions(
        step: 1,
        endWhenEmpty: true,
        inputAvailable: () => available,
        onFocused: h.focused.add,
      );
      available = false;
      await pending;
      expect(h.focused, isEmpty);
      expect(h.session.endTurnCalls, 0);
    },
  );

  test('city production is restored only when the engine lists it', () async {
    final h = _Harness(researchOnly: true);
    addTearDown(h.controller.dispose);
    await h.start();
    await h.select((col: 1, row: 1));
    expect(
      h.ready.recipient
          .controlledCityById('preview-city')
          ?.ownedDetails
          ?.productionQueue,
      isNull,
    );
    await h.primary();
    expect(h.ready.interaction.production?.catalogOpen, isFalse);
    expect(h.ready.interaction.researchFocused, isTrue);
    expect(h.focused.single, isA<PendingResearchTurnActionView>());
  });
}

final class _Harness {
  _Harness({
    bool worker = false,
    bool cityOnly = false,
    bool researchOnly = false,
    bool emptyWork = false,
    PendingActionView? pending,
    CityFoundingDraftView? founding,
  }) {
    scene = testMapScene(
      units: [
        testVisibleUnit(
          canOfferCityFounding: true,
          kind: worker ? VisibleUnitKind.worker : VisibleUnitKind.commander,
        ),
      ],
      cities: [testCityView()],
      pendingAction: pending,
      cityFoundingDraft: founding,
    );
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(),
      routeResult: testRoutePlanView(),
      cityInspection: testCityInspectionView(),
      cityFoundingOptionsResult: testCityFoundingOptionsView(),
      workerOptionsResult: WorkerOptionsView(
        stamp: scene.player.stamp,
        unitId: 'preview-commander',
        coordinate: (col: 0, row: 0),
        improvements: const [
          WorkerImprovementOptionView(
            improvement: FieldImprovementKind.farm,
            buildTurns: 3,
          ),
        ],
        canAssign: false,
        canBuildRoad: false,
        automation: null,
      ),
    );
    session.pendingTurnActionsResult = PendingTurnActionsView(
      stamp: scene.player.stamp,
      actorPlayerId: scene.player.actorPlayerId,
      canActivate: true,
      actions: [
        if (!emptyWork && !cityOnly && !researchOnly)
          const PendingUnitTurnActionView(
            unitId: 'preview-commander',
            coordinate: (col: 0, row: 0),
          ),
        if (!emptyWork && !researchOnly)
          const PendingCityProductionTurnActionView(
            cityId: 'preview-city',
            coordinate: (col: 1, row: 1),
          ),
        if (!emptyWork && !cityOnly) const PendingResearchTurnActionView(),
      ],
    );
    controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session),
    );
  }

  late final MapScene scene;
  late final FakeGameSession session;
  late final MapCoordinator controller;
  final focused = <PendingTurnActionView>[];
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> start() async {
    await controller.load();
    await _settle();
  }

  Future<void> select(MapHexCoordinate coordinate) async {
    controller.select(coordinate);
    await _settle();
  }

  Future<void> primary() => controller.navigateTurnActions(
    step: 1,
    endWhenEmpty: true,
    inputAvailable: () => true,
    onFocused: focused.add,
  );
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);
