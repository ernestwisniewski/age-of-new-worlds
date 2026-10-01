import 'dart:async';

import '../../logistics/application/unit_logistics_options_freshness.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../unit_actions/application/action_deck_state.dart';
import '../../unit_actions/application/active_order_cancellation_intent.dart';
import '../../unit_actions/application/unit_action_command_runner.dart';
import '../../unit_actions/application/unit_action_intent.dart';
import '../../unit_actions/application/unit_action_toolbar_ownership.dart';
import '../../unit_actions/read_model/unit_action_view.dart';
import '../read_model/player_map_view.dart';
import 'game_session_state.dart';
import 'map_interaction_state.dart';
import 'unit_action_state_reducer.dart';

part 'unit_action_command_request.dart';
part 'unit_action_workflow_state.dart';

typedef UnitActionStateReader = GameSessionState Function();
typedef UnitActionStatePublisher = void Function(GameSessionReady value);
typedef UnitActionDisposed = bool Function();
typedef UnitActionSelectionRetained = void Function(String unitId);
typedef UnitActionScopeReader = Object? Function();
typedef UnitActionCommandContextGuard = bool Function(GameSessionReady state);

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

  bool canCancelActiveOrder({required GameSessionState state}) =>
      _cancelableActiveOrder(state) != null;

  void executeActiveOrderCancellation({
    required ActiveOrderCancellationIntent intent,
    required UnitActionStateReader readState,
    required UnitActionStatePublisher publish,
    required UnitActionDisposed isDisposed,
    required UnitActionSelectionRetained onSelectionRetained,
    UnitActionScopeReader readScope = _defaultUnitActionScope,
  }) {
    unawaited(
      _execute(UnitActionKindView.cancel, (
        readState: readState,
        publish: publish,
        isDisposed: isDisposed,
        onSelectionRetained: onSelectionRetained,
        readScope: readScope,
      ), cancellation: intent),
    );
  }

  void execute({
    required UnitActionKindView action,
    required UnitActionStateReader readState,
    required UnitActionStatePublisher publish,
    required UnitActionDisposed isDisposed,
    required UnitActionSelectionRetained onSelectionRetained,
    UnitActionScopeReader readScope = _defaultUnitActionScope,
    UnitActionIntent? expectedIntent,
    UnitActionCommandContextGuard? isContextCurrent,
  }) {
    unawaited(
      _execute(
        action,
        (
          readState: readState,
          publish: publish,
          isDisposed: isDisposed,
          onSelectionRetained: onSelectionRetained,
          readScope: readScope,
        ),
        expectedIntent: expectedIntent,
        isContextCurrent: isContextCurrent,
      ),
    );
  }

  Future<void> _execute(
    UnitActionKindView action,
    _UnitActionCallbacks callbacks, {
    ActiveOrderCancellationIntent? cancellation,
    UnitActionIntent? expectedIntent,
    UnitActionCommandContextGuard? isContextCurrent,
  }) async {
    if (callbacks.isDisposed()) return;
    final current = _executionState(
      action,
      callbacks,
      cancellation,
      expectedIntent,
      isContextCurrent,
    );
    if (current == null) return;
    final request = _UnitActionCommand(
      ++_correlationId,
      action,
      callbacks.readScope(),
      current,
      cancellation: cancellation,
      expectedIntent: expectedIntent,
      isContextCurrent: isContextCurrent,
    );
    _command = request;
    callbacks.publish(_pending(current, action, request.id));
    if (_activeCommand(request, callbacks) == null) return;
    final completion = await _runner.execute(
      expectedRevision: request.stamp.revision,
      unitId: request.unitId,
      action: action,
      cancellationCommand: cancellation?.order.cancelCommand,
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
    _completeCommand(request, ready, completion, callbacks);
  }

  void _completeCommand(
    _UnitActionCommand request,
    GameSessionReady ready,
    UnitActionCommandCompletion completion,
    _UnitActionCallbacks callbacks,
  ) {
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

Object? _defaultUnitActionScope() => null;
