import '../../map/application/game_session_state.dart';
import '../../map/read_model/pending_action_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/pending_turn_actions_view.dart';
import 'automatic_turn_policy.dart';
import 'pending_turn_action_cursor.dart';
import 'turn_session_port.dart';

/// Serializes navigation intents while allowing each successful focus to advance its scope.
final class PendingTurnNavigation {
  PendingTurnNavigation({
    required this.session,
    required this.readState,
    required this.readScope,
    required this.focus,
    required this.endTurn,
    required this.onFailure,
    this.onWork,
  });

  final TurnSessionPort session;
  final GameSessionReady? Function() readState;
  final Object? Function() readScope;
  final Future<bool> Function(PendingTurnActionView) focus;
  final void Function() endTurn;
  final void Function(TurnSessionException) onFailure;
  final void Function(PendingTurnActionsView)? onWork;
  Future<void> _tail = Future.value();
  _NavigationBatch? _batch;

  Future<void> navigate({
    required int step,
    PendingTurnActionView? target,
    bool endWhenEmpty = false,
    void Function()? onEndTurn,
    AutomaticTurnPolicyBuilder? automatic,
    required bool Function() inputAvailable,
    bool Function()? focusAvailable,
    void Function(PendingTurnActionView)? onFocused,
  }) {
    if (!inputAvailable()) return Future.value();
    final batch = _batch ??= _NavigationBatch(readScope());
    batch.pending += 1;
    final result = _tail.then(
      (_) => _execute(
        batch,
        step,
        target,
        endWhenEmpty,
        onEndTurn ?? endTurn,
        automatic,
        inputAvailable,
        focusAvailable,
        onFocused,
      ),
    );
    _tail = result.whenComplete(() {
      batch.pending -= 1;
      if (batch.pending == 0 && identical(_batch, batch)) _batch = null;
    });
    return _tail;
  }

  Future<void> _execute(
    _NavigationBatch batch,
    int step,
    PendingTurnActionView? target,
    bool endWhenEmpty,
    void Function() submit,
    AutomaticTurnPolicyBuilder? automatic,
    bool Function() inputAvailable,
    bool Function()? focusAvailable,
    void Function(PendingTurnActionView)? onFocused,
  ) async {
    bool current() =>
        !batch.cancelled &&
        batch.scope != null &&
        batch.scope == readScope() &&
        inputAvailable();
    final initial = readState();
    if (!current() || initial == null) {
      batch.cancelled = true;
      return;
    }
    try {
      final work = await session.pendingTurnActions(
        expectedRevision: initial.recipient.stamp.revision,
      );
      final latest = readState();
      if (!current() || latest == null) {
        batch.cancelled = true;
        return;
      }
      _validate(work, latest);
      onWork?.call(work);
      await _activate(
        batch,
        work,
        latest,
        step,
        target,
        endWhenEmpty,
        submit,
        automatic,
        inputAvailable,
        focusAvailable,
        onFocused,
      );
    } on TurnSessionException catch (error) {
      if (current()) onFailure(error);
      batch.cancelled = true;
    } on Object catch (error, stack) {
      if (current()) {
        onFailure(
          TurnSessionException(
            code: 'unexpected_turn_navigation_failure',
            message: 'Pending turn work could not be loaded.',
            diagnosticCause: error,
            diagnosticStackTrace: stack,
          ),
        );
      }
      batch.cancelled = true;
    }
  }

  Future<void> _activate(
    _NavigationBatch batch,
    PendingTurnActionsView work,
    GameSessionReady state,
    int step,
    PendingTurnActionView? target,
    bool endWhenEmpty,
    void Function() submit,
    AutomaticTurnPolicyBuilder? automatic,
    bool Function() inputAvailable,
    bool Function()? focusAvailable,
    void Function(PendingTurnActionView)? onFocused,
  ) async {
    if (!work.canActivate) {
      batch.cancelled = true;
      return;
    }
    final policy = automatic?.call(work, state);
    if (policy != null && !policy.canAdvance(work, state)) return;
    if (target != null) {
      final action = pendingTurnActionTarget(work.actions, target);
      if (action == null) {
        batch.cancelled = true;
        return;
      }
      await _focus(batch, action, focusAvailable ?? inputAvailable, onFocused);
      return;
    }
    if (work.actions.isEmpty) {
      if (state.recipient.pendingAction is PendingResearchSelectionView) return;
      if (policy?.endTurn ?? endWhenEmpty) {
        batch.cancelled = true;
        submit();
      }
      return;
    }
    // Explicit navigation cycles from the current focus. After an order
    // or a turn change the first remaining decision has priority.
    final action = policy == null
        ? pendingTurnActionAfter(work.actions, state, step)
        : work.actions.first;
    await _focus(batch, action, focusAvailable ?? inputAvailable, onFocused);
  }

  Future<void> _focus(
    _NavigationBatch batch,
    PendingTurnActionView action,
    bool Function() focusAvailable,
    void Function(PendingTurnActionView)? onFocused,
  ) async {
    if (!await focus(action)) {
      batch.cancelled = true;
      return;
    }
    batch.scope = readScope();
    if (focusAvailable()) onFocused?.call(action);
  }
}

final class _NavigationBatch {
  _NavigationBatch(this.scope);
  Object? scope;
  var pending = 0;
  var cancelled = false;
}

bool _sameStamp(SessionStampView a, SessionStampView b) =>
    (a.revision, a.stateDigest, a.mapHash, a.rulesetHash) ==
    (b.revision, b.stateDigest, b.mapHash, b.rulesetHash);

void _validate(PendingTurnActionsView work, GameSessionReady initial) {
  if (work.actorPlayerId != initial.recipient.actorPlayerId ||
      !_sameStamp(work.stamp, initial.recipient.stamp)) {
    throw const TurnSessionException(
      code: 'invalid_session_protocol',
      message: 'Pending turn work is stale.',
    );
  }
}
