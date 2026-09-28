import '../../map/application/game_session_state.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';
import 'activity_session_port.dart';
import 'activity_state.dart';

part 'activity_pages.dart';

typedef ActivityStateReader = GameSessionState Function();
typedef ActivityStatePublisher = void Function(GameSessionReady);
typedef ActivityDiagnosticReporter = void Function(String, Object, StackTrace);

final class ActivityWorkflow {
  ActivityWorkflow({
    required ActivitySessionPort session,
    required ActivityDiagnosticReporter diagnosticReporter,
  }) : _session = session,
       _diagnosticReporter = diagnosticReporter;
  final ActivitySessionPort _session;
  final ActivityDiagnosticReporter _diagnosticReporter;

  Future<ActivityHistoryView?> readLatest({
    required ActivityStateReader readState,
    required bool Function() isDisposed,
  }) async {
    final initial = _notificationState(readState(), isDisposed());
    if (initial == null) return null;
    try {
      final page = await _session.activityHistory(
        expectedRevision: initial.recipient.stamp.revision,
      );
      final current = _notificationState(readState(), isDisposed());
      if (current == null ||
          _identity(current.recipient) != _identity(initial.recipient) ||
          current.scene.map.mapId != initial.scene.map.mapId) {
        return null;
      }
      return _merge(page, null, initial.recipient, null);
    } on Object catch (error, stackTrace) {
      _diagnosticReporter(
        'activity_notification_read_failed',
        error,
        stackTrace,
      );
      return null;
    }
  }

  Future<void> inspect({
    ActivityCategoryView? category,
    bool earlier = false,
    required ActivityStateReader readState,
    required ActivityStatePublisher publish,
    required bool Function() isDisposed,
  }) async {
    final initial = readState();
    if (isDisposed() ||
        initial is! GameSessionReady ||
        initial.localHandoff.blocksGameplay ||
        initial.localAiTurn.blocksGameplay) {
      return;
    }
    final previous = initial.activity;
    final prior = earlier && previous?.category == category
        ? previous?.history
        : null;
    if (earlier && (prior?.nextBeforeSequence == null || previous!.loading)) {
      return;
    }
    final pending = ActivityState(
      category: category,
      history: prior,
      timeline: previous?.timeline,
      loading: true,
    );
    publish(initial.withActivity(pending));
    await _fetch(initial, pending, readState, publish, isDisposed);
  }

  Future<void> _fetch(
    GameSessionReady initial,
    ActivityState pending,
    ActivityStateReader readState,
    ActivityStatePublisher publish,
    bool Function() isDisposed,
  ) async {
    GameSessionReady? current() =>
        _current(readState(), initial, pending, isDisposed());
    try {
      final page = await _session.activityHistory(
        expectedRevision: initial.recipient.stamp.revision,
        beforeSequence: pending.history?.nextBeforeSequence,
        category: pending.category,
      );
      if (current() == null) return;
      final history = _merge(
        page,
        pending.history,
        initial.recipient,
        pending.category,
      );
      final timeline =
          pending.timeline ??
          await _session.activityTimeline(
            expectedRevision: initial.recipient.stamp.revision,
          );
      final ready = current();
      if (ready == null) return;
      _validateTimeline(timeline, history, ready.recipient);
      publish(
        ready.withActivity(
          ActivityState(
            category: pending.category,
            history: history,
            timeline: timeline,
          ),
        ),
      );
    } on ActivitySessionException catch (error, stackTrace) {
      final ready = current();
      if (ready == null) return;
      if (error.diagnosticCause != null) {
        _diagnosticReporter(
          error.code,
          error.diagnosticCause!,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
      publish(_sessionFailure(ready, pending, error));
    } on Object catch (error, stackTrace) {
      final ready = current();
      if (ready == null) return;
      _diagnosticReporter('unexpected_activity_failure', error, stackTrace);
      publish(_failure(ready, pending, ActivityFailureCode.requestFailed));
    }
  }

  void close({
    required ActivityStateReader readState,
    required ActivityStatePublisher publish,
  }) {
    final ready = readState();
    if (ready is GameSessionReady && ready.activity != null) {
      publish(ready.withActivity(null));
    }
  }
}

GameSessionReady? _notificationState(GameSessionState state, bool disposed) =>
    !disposed &&
        state is GameSessionReady &&
        !state.localHandoff.blocksGameplay &&
        !state.localAiTurn.blocksGameplay
    ? state
    : null;

GameSessionReady? _current(
  GameSessionState state,
  GameSessionReady initial,
  ActivityState pending,
  bool disposed,
) =>
    !disposed &&
        state is GameSessionReady &&
        identical(state.activity, pending) &&
        _identity(state.recipient) == _identity(initial.recipient) &&
        state.scene.map.mapId == initial.scene.map.mapId
    ? state
    : null;

GameSessionReady _sessionFailure(
  GameSessionReady ready,
  ActivityState pending,
  ActivitySessionException error,
) {
  final resynced = error.resyncedPlayer;
  if (resynced != null &&
      (
            resynced.actorPlayerId,
            resynced.stamp.mapHash,
            resynced.stamp.rulesetHash,
          ) ==
          (
            ready.recipient.actorPlayerId,
            ready.recipient.stamp.mapHash,
            ready.recipient.stamp.rulesetHash,
          )) {
    return ready.withRecipient(resynced).withActivity(null);
  }
  return _failure(
    ready,
    pending,
    error.code == 'invalid_session_protocol' || resynced != null
        ? ActivityFailureCode.responseIncompatible
        : ActivityFailureCode.requestFailed,
  );
}

GameSessionReady _failure(
  GameSessionReady ready,
  ActivityState pending,
  ActivityFailureCode failure,
) => ready.withActivity(
  ActivityState(
    category: pending.category,
    history: pending.history,
    timeline: pending.timeline,
    failure: failure,
  ),
);

(String, int, String, String, String) _identity(PlayerMapView player) => (
  player.actorPlayerId,
  player.stamp.revision,
  player.stamp.stateDigest,
  player.stamp.mapHash,
  player.stamp.rulesetHash,
);

(int, String, String, String) _stamp(SessionStampView value) =>
    (value.revision, value.stateDigest, value.mapHash, value.rulesetHash);
