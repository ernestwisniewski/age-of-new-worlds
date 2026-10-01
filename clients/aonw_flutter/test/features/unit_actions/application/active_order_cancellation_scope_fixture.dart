import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/unit_action_workflow.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/active_order_cancellation_intent.dart';
import 'package:aonw_flutter/features/unit_actions/application/unit_action_command_runner.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';

import '../../../support/map_test_fixture.dart';
import '../../map/application/map_active_order_cancellation_fixture.dart';
import 'unit_action_command_scope_fixture.dart';

final class ActiveOrderCancellationScopeFixture {
  ActiveOrderCancellationScopeFixture({
    this.command = ActiveUnitOrderCancelCommandView.workerJobCancel,
  }) {
    state = state.withRecipient(
      cancellationPlayer(command: command, stamp: state.recipient.stamp),
    );
    final options = cancellationOptions(
      unitId: unitId,
      stamp: state.recipient.stamp,
      order: cancellationOrder(command),
    );
    state = state.withInteraction(
      state.interaction.copyWith(
        actionDeck: state.interaction.actionDeck!.copyWith(
          options: options,
          queryCorrelationId: 7,
        ),
      ),
    );
    workflow = UnitActionWorkflow(
      runner: UnitActionCommandRunner(
        session: base.session,
        workerSession: workers,
        diagnosticReporter: (code, _, _) => base.diagnostics.add(code),
      ),
    );
  }

  static const unitId = 'preview-commander';
  final ActiveUnitOrderCancelCommandView command;
  final base = UnitActionCommandScopeFixture();
  final workers = DeferredOrderWorkerSession();
  late final UnitActionWorkflow workflow;

  GameSessionReady get state => base.state;
  set state(GameSessionReady value) => base.state = value;
  int get commandCount =>
      base.session.commands.length + workers.commands.length;

  ActiveOrderCancellationIntent capture() {
    final deck = state.interaction.actionDeck!;
    return ActiveOrderCancellationIntent(
      unitId: unitId,
      actorPlayerId: state.recipient.actorPlayerId,
      stamp: state.recipient.stamp,
      scope: base.scope,
      queryCorrelationId: deck.queryCorrelationId,
      options: deck.options!,
      order: deck.options!.activeOrder!,
    );
  }

  PlayerMapView acceptedPlayer() => cancellationPlayer(
    command: command,
    stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
    cancelled: true,
  );

  void execute(ActiveOrderCancellationIntent intent) =>
      workflow.executeActiveOrderCancellation(
        intent: intent,
        readState: () => state,
        readScope: () => base.scope,
        isDisposed: () => base.disposed,
        onSelectionRetained: base.refreshedUnits.add,
        publish: (value) {
          state = value;
          base.publications.add(value);
          base.afterPublication?.call(value);
        },
      );

  void changeContext(String change) {
    switch (change) {
      case 'scope':
        base.scope = Object();
      case 'disposed':
        base.disposed = true;
      case 'selection':
        state = state.withInteraction(
          state.interaction.copyWith(selectedUnitId: 'unit-b'),
        );
      case 'query':
        state = state.withInteraction(
          state.interaction.copyWith(
            actionDeck: state.interaction.actionDeck!.copyWith(
              queryCorrelationId: 8,
            ),
          ),
        );
      case 'query loading':
        state = state.withInteraction(
          state.interaction.copyWith(
            actionDeck: state.interaction.actionDeck!.copyWith(loading: true),
          ),
        );
      case 'replacement descriptor':
        state = state.withInteraction(
          state.interaction.copyWith(
            actionDeck: state.interaction.actionDeck!.copyWith(
              options: cancellationOptions(
                unitId: unitId,
                stamp: state.recipient.stamp,
                order: cancellationOrder(command),
              ),
            ),
          ),
        );
      case 'actor':
        state = state.withRecipient(base.recipient(actor: 'new-actor'));
      default:
        state = state.withRecipient(
          base.recipient(
            stamp: changedCancellationStamp(state.recipient.stamp, change),
          ),
        );
    }
  }

  void openDecision(String decision) {
    final interaction = state.interaction;
    final stamp = state.recipient.stamp;
    state = state.withInteraction(switch (decision) {
      'attack' => interaction.copyWith(
        attackTargeting: AttackSelectionIntent(unitId: unitId, stamp: stamp),
      ),
      'combat' => interaction.copyWith(
        combat: const CombatState(
          attackerUnitId: unitId,
          defenderCoordinate: (col: 1, row: 0),
        ),
      ),
      'worker' => interaction.copyWith(
        worker: const WorkerState(unitId: unitId, actionsOpen: true),
      ),
      'founding' => interaction.copyWith(
        city: const CityState(founderUnitId: unitId),
      ),
      'merchant' => interaction.copyWith(
        unitLogistics: UnitLogisticsState(
          unitId: unitId,
          merchantSelection: MerchantSelectionIntent(
            mode: MerchantSelectionMode.tradeRoute,
            unitId: unitId,
            stamp: stamp,
            actorPlayerId: state.recipient.actorPlayerId,
            scope: base.scope,
            queryCorrelationId: 1,
          ),
        ),
      ),
      'route' => interaction.copyWith(route: testRoutePlanView()),
      _ => throw ArgumentError.value(decision),
    });
  }
}

SessionStampView changedCancellationStamp(
  SessionStampView current,
  String field,
) => SessionStampView(
  revision: current.revision + (field == 'revision' ? 2 : 0),
  stateDigest: field == 'stateDigest' ? 'd' * 64 : current.stateDigest,
  mapHash: field == 'mapHash' ? 'e' * 64 : current.mapHash,
  rulesetHash: field == 'rulesetHash' ? 'f' * 64 : current.rulesetHash,
);
