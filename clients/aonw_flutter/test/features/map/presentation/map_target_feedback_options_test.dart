import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'automation marker yields to previews and hides stale or unseen work',
    () {
      final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
      final scene = testMapScene(units: [unit]);
      const target = (col: 1, row: 0);
      final worker = WorkerState(
        unitId: unit.id,
        options: WorkerOptionsView(
          stamp: scene.player.stamp,
          unitId: unit.id,
          coordinate: unit.coordinate,
          improvements: const [],
          blockedImprovements: const [
            WorkerBlockedImprovementView(
              improvement: FieldImprovementKind.mine,
              reason: WorkerImprovementBlockView.requiresTerrain,
            ),
          ],
          canAssign: false,
          canBuildRoad: false,
          automation: const WorkerAutomationOptionView(
            target: target,
            action: AssignWorkerAutomationActionView(),
            movementCostUnits: 3,
            metrics: WorkerAutomationMetricsView(
              tilesExamined: 2,
              legalityEvaluations: 3,
              routesPlanned: 1,
            ),
          ),
        ),
      );
      final selected = MapInteractionState(
        selected: unit.coordinate,
        selectedUnitId: unit.id,
        worker: worker,
        moveTargeting: true,
      );
      MapTargetFeedbackView? feedback({
        MapInteractionState? interaction,
        MapHexCoordinate? cursor,
        MapHexCoordinate? inspection,
        PlayerMapView? player,
      }) => projectMapTargetFeedback(
        map: scene.map,
        player: player ?? scene.player,
        interaction: interaction ?? selected,
        cursor: cursor,
        inspectionCoordinate: inspection,
      );
      final suggestion = feedback()!;
      expect(suggestion.coordinate, target);
      expect(suggestion.kind, MapTargetFeedbackKind.worker);
      expect(suggestion.status, MapTargetFeedbackStatus.informational);
      expect(suggestion.costUnits, 3);
      expect(feedback(cursor: target)?.kind, MapTargetFeedbackKind.move);
      expect(feedback(inspection: target)?.kind, MapTargetFeedbackKind.inspect);
      final panel = feedback(
        interaction: selected.copyWith(
          worker: worker.copyWith(actionsOpen: true),
        ),
      )!;
      expect(panel.coordinate, unit.coordinate);
      expect(panel.status, MapTargetFeedbackStatus.blocked);
      for (final player in [
        targetFeedbackPlayer(
          scene.player,
          stamp: testSessionStamp(revision: 1),
        ),
        targetFeedbackPlayer(
          scene.player,
          fog: MapFogView(
            enabled: true,
            discoveredHexes: const [target],
            visibleHexes: [unit.coordinate],
          ),
        ),
      ]) {
        expect(feedback(player: player)?.coordinate, unit.coordinate);
        expect(feedback(player: player)?.costUnits, isNull);
      }
      expect(
        feedback(
          interaction: selected.copyWith(movementPending: true),
        )?.costUnits,
        isNull,
      );
    },
  );

  final scene = testMapScene(
    units: [testVisibleUnit()],
    cities: [testCityView()],
  );
  MapTargetFeedbackView? project(
    MapInteractionState interaction, {
    MapHexCoordinate? cursor,
    PlayerMapView? player,
  }) => projectMapTargetFeedback(
    map: scene.map,
    player: player ?? scene.player,
    interaction: interaction,
    cursor: cursor,
  );
  final worker = WorkerState(
    unitId: 'preview-commander',
    actionsOpen: true,
    options: WorkerOptionsView(
      stamp: testSessionStamp(),
      unitId: 'preview-commander',
      coordinate: const (col: 0, row: 0),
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
  final logistics = UnitLogisticsState(
    unitId: 'preview-commander',
    merchantSelection: MerchantSelectionIntent(
      mode: MerchantSelectionMode.tradeRoute,
      unitId: 'preview-commander',
      stamp: testSessionStamp(),
      actorPlayerId: scene.player.actorPlayerId,
      scope: Object(),
      queryCorrelationId: 0,
    ),
    options: UnitLogisticsOptionsView(
      movementUnitsPerPoint: 2,
      merchantRouteAvailability: MerchantActionAvailabilityView.available,
      merchantTravelAvailability: MerchantActionAvailabilityView.noDestination,
      stamp: testSessionStamp(),
      unitId: 'preview-commander',
      autoExplore: null,
      merchantRouteDestinations: const [
        MerchantDestinationOptionView(
          estimatedTurns: 3,
          cityId: 'preview-city',
          totalCostUnits: 12,
        ),
      ],
      merchantTravelDestinations: const [],
      detachments: const [],
    ),
  );

  test(
    'worker preview is limited to its queried hex and persists for touch',
    () {
      final interaction = MapInteractionState(
        selectedUnitId: 'preview-commander',
        worker: worker,
      );
      expect(project(interaction)!.kind, MapTargetFeedbackKind.worker);
      expect(project(interaction)!.status, MapTargetFeedbackStatus.available);
      final selected = project(
        interaction.copyWith(
          worker: worker.copyWith(
            previewedImprovement: FieldImprovementKind.farm,
          ),
        ),
      )!;
      expect(selected.status, MapTargetFeedbackStatus.selected);
      expect(selected.turns, 3);
      final otherHex = project(interaction, cursor: (col: 1, row: 0))!;
      expect(otherHex.kind, MapTargetFeedbackKind.inspect);
      expect(otherHex.status, MapTargetFeedbackStatus.informational);
      expect(otherHex.turns, isNull);
    },
  );

  test(
    'active trade destinations are available and only resolve disclosed city IDs',
    () {
      final interaction = MapInteractionState(
        selectedUnitId: 'preview-commander',
        unitLogistics: logistics,
      );
      final destination = project(interaction, cursor: (col: 1, row: 1))!;
      expect(destination.kind, MapTargetFeedbackKind.trade);
      expect(destination.status, MapTargetFeedbackStatus.available);
      expect(destination.costUnits, 12);
      expect(destination.turns, 3);
      expect(
        project(interaction, cursor: (col: 2, row: 1))!.kind,
        MapTargetFeedbackKind.inspect,
      );
      final hidden = targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [],
          visibleHexes: const [(col: 0, row: 0)],
        ),
      );
      expect(
        project(interaction, player: hidden, cursor: (col: 1, row: 1)),
        isNull,
      );
    },
  );

  test('idle merchant does not expose unioned route or travel affordances', () {
    final interaction = MapInteractionState(
      selectedUnitId: 'preview-commander',
      unitLogistics: logistics.copyWith(clearMerchantSelection: true),
    );
    final destination = project(interaction, cursor: (col: 1, row: 1))!;
    expect(destination.kind, MapTargetFeedbackKind.inspect);
    expect(destination.costUnits, isNull);
    expect(destination.turns, isNull);
  });

  test(
    'stale worker and logistics options never expose costs or availability',
    () {
      final stale = targetFeedbackPlayer(
        scene.player,
        stamp: testSessionStamp(revision: 1),
      );
      final workerFeedback = project(
        MapInteractionState(
          selectedUnitId: 'preview-commander',
          worker: worker,
        ),
        player: stale,
      )!;
      expect(workerFeedback.status, MapTargetFeedbackStatus.informational);
      expect(workerFeedback.turns, isNull);
      final trade = project(
        MapInteractionState(
          selectedUnitId: 'preview-commander',
          unitLogistics: logistics,
        ),
        player: stale,
        cursor: (col: 1, row: 1),
      )!;
      expect(trade.kind, MapTargetFeedbackKind.inspect);
      expect(trade.costUnits, isNull);
    },
  );
}
