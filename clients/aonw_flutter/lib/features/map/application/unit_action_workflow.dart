import 'dart:async';

import '../../logistics/application/unit_logistics_options_freshness.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../unit_actions/application/action_deck_state.dart';
import '../../unit_actions/application/unit_action_command_runner.dart';
import '../../unit_actions/read_model/unit_action_view.dart';
import '../read_model/player_map_view.dart';
import 'game_session_state.dart';
import 'map_interaction_state.dart';
import 'unit_action_state_reducer.dart';

part 'unit_action_command_request.dart';

typedef UnitActionStateReader = GameSessionState Function();
typedef UnitActionStatePublisher = void Function(GameSessionReady value);
typedef UnitActionDisposed = bool Function();
typedef UnitActionSelectionRetained = void Function(String unitId);
typedef UnitActionScopeReader = Object? Function();

typedef _UnitActionCallbacks = ({
  UnitActionStateReader readState,
  UnitActionStatePublisher publish,
  UnitActionDisposed isDisposed,
  UnitActionSelectionRetained onSelectionRetained,
  UnitActionScopeReader readScope,
});

final class UnitActionWorkflow {
  UnitActionWorkflow({required UnitActionCommandRunner runner})
    : _runner = runner;

  final UnitActionCommandRunner _runner;
  var _correlationId = 0;
  _UnitActionCommand? _command;

  bool canExecute({
    required GameSessionState state,
    required UnitActionKindView action,
  }) => _actionable(state, action) != null;

  void execute({
    required UnitActionKindView action,
    required UnitActionStateReader readState,
    required UnitActionStatePublisher publish,
    required UnitActionDisposed isDisposed,
    required UnitActionSelectionRetained onSelectionRetained,
    UnitActionScopeReader readScope = _defaultUnitActionScope,
  }) {
    unawaited(
      _execute(action, (
        readState: readState,
        publish: publish,
        isDisposed: isDisposed,
        onSelectionRetained: onSelectionRetained,
        readScope: readScope,
      )),
    );
  }

  Future<void> _execute(
    UnitActionKindView action,
    _UnitActionCallbacks callbacks,
  ) async {
    if (callbacks.isDisposed()) return;
    final current = _actionable(callbacks.readState(), action);
    if (current == null) return;
    final request = _UnitActionCommand(
      ++_correlationId,
      action,
      callbacks.readScope(),
      current,
    );
    _command = request;
    callbacks.publish(_pending(current, action, request.id));
    if (_activeCommand(request, callbacks) == null) return;
    final completion = await _runner.execute(
      expectedRevision: request.stamp.revision,
      unitId: request.unitId,
      action: action,
      isCurrent: (resynced) =>
          _activeCommand(request, callbacks, resynced: resynced) != null,
    );
    final ready = _activeCommand(
      request,
      callbacks,
      accepted: completion.result?.player,
      resynced: completion.resyncedPlayer,
    );
    if (ready == null) return;
    final compatible = _unitActionCompletionMatches(completion, request)
        ? completion
        : const UnitActionCommandCompletion.failed(
            UnitActionFailure(UnitActionFailureViewCode.responseIncompatible),
          );
    final reduced = reduceUnitActionCompletion(ready, compatible);
    _command = null;
    final selectedUnitId = reduced.interaction.selectedUnitId;
    if (selectedUnitId == null) {
      callbacks.publish(reduced);
      return;
    }
    callbacks.publish(
      reduced.withInteraction(
        reduced.interaction.copyWith(
          unitLogistics: UnitLogisticsState.loading(selectedUnitId),
        ),
      ),
    );
    if (_unitActionRefreshContextIsCurrent(request, reduced, callbacks)) {
      callbacks.onSelectionRetained(selectedUnitId);
    }
  }
}

GameSessionReady? _actionable(
  GameSessionState state,
  UnitActionKindView action,
) {
  if (state is! GameSessionReady) return null;
  final interaction = state.interaction;
  final deck = interaction.actionDeck;
  final unitId = interaction.selectedUnitId;
  if (deck == null || unitId == null) return null;
  final blocked = [
    !unitLogisticsGameplayAvailable(state),
    state.recipient.controlledUnitById(unitId) == null,
    interaction.movementPending,
    state.research.commandPending,
    state.diplomacy.commandPending,
    interaction.combat?.commandPending ?? false,
    interaction.combat?.loading ?? false,
    interaction.unitLogistics?.commandPending ?? false,
    interaction.worker?.commandPending ?? false,
    interaction.city?.commandPending ?? false,
    interaction.production?.commandPending ?? false,
    interaction.artifact?.commandPending ?? false,
    !_queryAllows(state, deck, action),
    deck.commandPending,
    deck.unitId != unitId,
  ];
  return blocked.contains(true) ? null : state;
}

bool _queryAllows(
  GameSessionReady state,
  ActionDeckViewState deck,
  UnitActionKindView action,
) {
  final options = deck.options;
  if (deck.loading ||
      deck.queryFailure != null ||
      options == null ||
      options.unitId != deck.unitId) {
    return false;
  }
  final stamp = state.recipient.stamp;
  return (
            options.stamp.revision,
            options.stamp.stateDigest,
            options.stamp.mapHash,
            options.stamp.rulesetHash,
          ) ==
          (
            stamp.revision,
            stamp.stateDigest,
            stamp.mapHash,
            stamp.rulesetHash,
          ) &&
      options.permits(action);
}

GameSessionReady _pending(
  GameSessionReady current,
  UnitActionKindView action,
  int correlationId,
) => current.withInteraction(
  current.interaction.copyWith(
    clearReachable: true,
    clearRoute: true,
    clearMovementError: true,
    clearCombat: true,
    actionDeck: current.interaction.actionDeck!.copyWith(
      correlationId: correlationId,
      inFlightAction: action,
      clearFailure: true,
    ),
  ),
);

Object? _defaultUnitActionScope() => null;
