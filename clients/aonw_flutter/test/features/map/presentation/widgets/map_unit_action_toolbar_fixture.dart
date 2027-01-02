import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../application/map_unit_action_intent_fixture.dart';

final class UnitActionToolbarFixture {
  UnitActionToolbarFixture({
    required UnitActionKindView action,
    ImprovementImpactView? improvementImpact,
    ({int cities, int units}) roadImpact = (cities: 2, units: 3),
    bool attackAvailable = false,
  }) {
    improvementImpact ??= testImprovementImpact(action);
    final hasOrder = action == UnitActionKindView.cancel;
    final repair =
        action == UnitActionKindView.repairRoad ||
        action == UnitActionKindView.repairImprovement;
    if (repair) _kind = VisibleUnitKind.worker;
    if (!hasOrder) {
      harness.setScene(
        testMapScene(
          units: [
            testVisibleUnit(kind: _kind),
            testVisibleUnit(
              id: intentUnitB,
              kind: _kind,
              coordinate: (col: 1, row: 0),
            ),
          ],
          fieldImprovements: _improvements(improvementImpact, repair),
          roads: [
            if (action.affectsRoad)
              for (final col in [0, 1])
                RoadView(
                  coordinate: (col: col, row: 0),
                  ownedDamage: repair,
                  condition: repair
                      ? TransportConditionView.pillaged
                      : TransportConditionView.operational,
                ),
          ],
        ),
      );
    }
    for (final id in [intentUnitA, intentUnitB]) {
      harness.actions.repeatedOptions[id] = testUnitActionOptions(
        stamp: harness.map.scene.player.stamp,
        unitId: id,
        hasCancelableOrder: hasOrder,
        roadAction: action.affectsRoad ? action : null,
        roadImpact: roadImpact,
        improvementImpact: improvementImpact,
        activeOrder: hasOrder
            ? const ActiveUnitOrderView(
                kind: ActiveUnitOrderKindView.other,
                cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
                cancellationRejectionCode: null,
              )
            : null,
        attack: attackAvailable
            ? UnitAttackOptionsView(
                supportsAttack: true,
                rejectionCode: null,
                targets: [],
              )
            : const UnitAttackOptionsView.unavailable(),
      );
    }
    controller = MapPresentationController.fromCoordinator(harness.controller);
  }

  static List<FieldImprovementView> _improvements(
    ImprovementImpactView? improvementImpact,
    bool repair,
  ) => [
    if (improvementImpact != null)
      for (final col in [0, 1])
        FieldImprovementView(
          coordinate: (col: col, row: 0),
          improvement: improvementImpact.improvement,
          ownedByRecipient: repair,
          pillaged: repair,
        ),
  ];

  VisibleUnitKind _kind = VisibleUnitKind.commander;
  final harness = UnitActionIntentFixture();
  late final MapPresentationController controller;

  GameSessionReady get ready => controller.state as GameSessionReady;
  UnitActionOptionsView get options => ready.interaction.actionDeck!.options!;
  UnitActionIntentSession get actions => harness.actions;

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    addTearDown(controller.dispose);
    final frames = SpriteFrames.createScope();
    addTearDown(frames.dispose);
    await tester.runAsync(
      () => frames.preload([MapSpriteCatalog.idleUnitSequence(_kind).frame(0)]),
    );
    await controller.load();
    await tester.pumpWidget(
      LocalizedTestApp(
        theme: AonwTheme.dark,
        locale: locale,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => TurnPresentationOverlays(
              turn: ready.recipient.turnView,
              turnMode: ready.recipient.turnMode,
              action: ready.turnAction,
              localAiTurn: ready.localAiTurn,
              onPrimaryAction: () async {},
              selection: MapSelectionOverlay(
                scene: ready.scene,
                interaction: ready.interaction,
                controller: controller,
              ),
            ),
          ),
        ),
      ),
    );
    controller.selectUnit(intentUnitA);
    await tester.pumpAndSettle();
  }

  Future<void> selectWithoutRebuild(
    WidgetTester tester,
    List<String> unitIds,
  ) => tester.runAsync(() async {
    for (final id in unitIds) {
      controller.selectUnit(id);
      await pumpEventQueue();
    }
  });

  Future<void> finishCommand(WidgetTester tester) async {
    final command = actions.commands.single;
    command.result.complete(
      UnitActionResultView.rejected(
        action: command.action,
        unitId: command.unitId,
        code: UnitActionRejectionCodeView.unitBusy,
      ),
    );
    await tester.pumpAndSettle();
  }
}
