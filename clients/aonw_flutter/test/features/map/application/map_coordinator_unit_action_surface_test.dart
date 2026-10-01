import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_attack_options_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'map_merchant_selection_fixture.dart';
import 'map_unit_action_intent_fixture.dart';

void main() {
  for (final decision in [
    'attack',
    'worker',
    'merchant',
    'founding',
    'route',
  ]) {
    test(
      'opening $decision blocks the retained routine entry until local cancel',
      () async {
        final h = _fixture(decision);
        addTearDown(h.controller.dispose);
        await h.load();
        final old = h.capture(UnitActionKindView.skip);
        await _open(h, decision);
        expect(h.options, same(old.options));
        expect(
          h.ready.interaction.actionDeck!.queryCorrelationId,
          old.queryCorrelationId,
        );
        _expectOpen(h, decision);
        h.controller.executeUnitActionIntent(intent: old);
        expect(h.actions.commands, isEmpty);
        expect(
          h.controller.captureUnitAction(
            UnitActionKindView.skip,
            expectedOptions: h.options,
          ),
          isNull,
        );
        h.controller.cancelInteraction();
        await pumpEventQueue();
        h.controller.executeUnitActionIntent(intent: old);
        expect(h.actions.commands.single.action, UnitActionKindView.skip);
        expect(h.actions.commands.single.unitId, intentUnitA);
      },
    );
  }

  test(
    'hovering an idle routine surface keeps its captured control valid',
    () async {
      final h = UnitActionIntentFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final intent = h.capture(UnitActionKindView.fortify);
      h.controller.hover((col: 3, row: 0));
      h.controller.hover(null);
      h.controller.executeUnitActionIntent(intent: intent);
      expect(h.actions.commands.single.action, UnitActionKindView.fortify);
      expect(h.actions.commands.single.unitId, intentUnitA);
    },
  );
}

UnitActionIntentFixture _fixture(String decision) {
  final h = UnitActionIntentFixture(
    sourceKind: switch (decision) {
      'worker' => VisibleUnitKind.worker,
      'merchant' => VisibleUnitKind.merchant,
      'founding' => VisibleUnitKind.settler,
      _ => VisibleUnitKind.commander,
    },
    logisticsOptions: merchantSelectionOptions(),
    workerOptions: WorkerOptionsView(
      stamp: testSessionStamp(),
      unitId: intentUnitA,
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
  if (decision == 'attack') {
    h.setScene(
      testMapScene(
        units: [
          testVisibleUnit(),
          testVisibleUnit(id: intentUnitB, coordinate: (col: 1, row: 0)),
        ],
      ),
    );
    h.actions.repeatedOptions[intentUnitA] = testUnitActionOptions(
      stamp: h.map.scene.player.stamp,
      hasCancelableOrder: false,
      attack: UnitAttackOptionsView(
        supportsAttack: true,
        canStartTargeting: true,
        rejectionCode: null,
        targets: [],
      ),
    );
  }
  return h;
}

Future<void> _open(UnitActionIntentFixture h, String decision) async {
  switch (decision) {
    case 'attack':
      h.controller.startAttackTargeting();
    case 'worker':
      h.controller.setWorkerActionsOpen(true);
    case 'merchant':
      h.controller.startMerchantSelection(MerchantSelectionMode.tradeRoute);
    case 'founding':
      h.controller.openCityFounding();
    case 'route':
      h.controller.select((col: 2, row: 0));
  }
  await pumpEventQueue();
}

void _expectOpen(UnitActionIntentFixture h, String decision) {
  final interaction = h.ready.interaction;
  switch (decision) {
    case 'attack':
      expect(interaction.attackTargeting, isNotNull);
    case 'worker':
      expect(interaction.worker!.actionsOpen, isTrue);
    case 'merchant':
      expect(interaction.unitLogistics!.merchantSelection, isNotNull);
    case 'founding':
      expect(interaction.city!.founderUnitId, intentUnitA);
    case 'route':
      expect(interaction.route, isNotNull);
  }
}
