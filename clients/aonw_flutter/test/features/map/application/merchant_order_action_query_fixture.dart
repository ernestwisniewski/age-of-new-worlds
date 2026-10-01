import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/unit_action_workflow.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_command_runner.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_intent.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_options_workflow.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_selection_fixture.dart';
import 'map_unit_action_intent_fixture.dart';

/// Drives only the real ActionDeck query workflow, keeping logistics unchanged.
final class MerchantOrderActionQueryFixture {
  MerchantOrderActionQueryFixture._(this.merchant, this.saved, this.state) {
    actions.stamp = state.recipient.stamp;
    actions.repeatedOptions[merchantUnitId] = saved.unitAction.options;
    queries = UnitActionOptionsWorkflow(
      session: actions,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
    // Continue beyond the query generation captured by the real coordinator.
    for (var index = 0; index < saved.unitAction.queryCorrelationId; index++) {
      queries.invalidate();
    }
    workflow = UnitActionWorkflow(
      runner: UnitActionCommandRunner(
        session: actions,
        diagnosticReporter: (code, _, _) => diagnostics.add(code),
      ),
    );
  }

  static Future<MerchantOrderActionQueryFixture> load(
    MerchantSelectionMode mode,
  ) async {
    final merchant = MerchantSelectionFixture(savedOrder: mode);
    await merchant.load();
    final saved = merchant.controller.captureMerchantOrderCancellation(
      mode,
      expectedOptions: merchant.options,
    )!;
    return MerchantOrderActionQueryFixture._(merchant, saved, merchant.ready);
  }

  final MerchantSelectionFixture merchant;
  final MerchantOrderCancellationIntent saved;
  GameSessionReady state;
  final actions = UnitActionIntentSession();
  final diagnostics = <String>[];
  final publications = <GameSessionReady>[];
  final refreshed = <String>[];
  late final UnitActionOptionsWorkflow queries;
  late final UnitActionWorkflow workflow;
  bool contextCurrent = true;
  void Function(GameSessionReady)? afterPublication;

  void refreshActionDeck() => queries.load(
    unitId: merchantUnitId,
    readState: () => state,
    publish: publish,
    readScope: () => saved.scope,
    isDisposed: () => false,
  );

  void publish(GameSessionReady value) {
    state = value;
    publications.add(value);
    afterPublication?.call(value);
  }

  void cancel([UnitActionIntent? intent]) => workflow.execute(
    action: UnitActionKindView.cancel,
    expectedIntent: intent ?? saved.unitAction,
    isContextCurrent: (_) => contextCurrent,
    readState: () => state,
    publish: publish,
    readScope: () => saved.scope,
    isDisposed: () => false,
    onSelectionRetained: refreshed.add,
  );

  UnitActionIntent freshEntry() {
    final deck = state.interaction.actionDeck!;
    return UnitActionIntent(
      action: UnitActionKindView.cancel,
      unitId: merchantUnitId,
      actorPlayerId: state.recipient.actorPlayerId,
      stamp: state.recipient.stamp,
      scope: saved.scope,
      queryCorrelationId: deck.queryCorrelationId,
      options: deck.options!,
    );
  }
}
