import '../../map/application/game_session_state.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/diplomacy_history_view.dart';
import 'diplomacy_history_state.dart';
import 'diplomacy_session_port.dart';
import 'diplomacy_state.dart';
import 'diplomacy_workflow.dart';

part 'diplomacy_history_pages.dart';

final class DiplomacyHistoryWorkflow {
  DiplomacyHistoryWorkflow({
    required DiplomacySessionPort session,
    required DiplomacyDiagnosticReporter diagnosticReporter,
  }) : _session = session,
       _diagnosticReporter = diagnosticReporter;
  final DiplomacySessionPort _session;
  final DiplomacyDiagnosticReporter _diagnosticReporter;

  Future<void> inspect({
    required String counterpartPlayerId,
    bool earlier = false,
    required DiplomacyStateReader readState,
    required DiplomacyStatePublisher publish,
    required DiplomacyDisposed isDisposed,
  }) async {
    final initial = readState();
    if (isDisposed() ||
        initial is! GameSessionReady ||
        initial.recipient.diplomacy.relationWith(counterpartPlayerId) == null) {
      return;
    }
    final previous = initial.diplomacy.history;
    final prior =
        earlier && previous?.counterpartPlayerId == counterpartPlayerId
        ? previous?.view
        : null;
    if (earlier && (prior?.earlierCursor == null || previous!.loading)) return;
    final pending = DiplomacyHistoryState(
      counterpartPlayerId: counterpartPlayerId,
      view: prior,
      loading: true,
    );
    publish(_withHistory(initial, pending));
    await _fetch(initial, pending, readState, publish, isDisposed);
  }

  Future<void> _fetch(
    GameSessionReady initial,
    DiplomacyHistoryState pending,
    DiplomacyStateReader readState,
    DiplomacyStatePublisher publish,
    DiplomacyDisposed isDisposed,
  ) async {
    GameSessionReady? current() =>
        _current(readState(), initial, pending, isDisposed());
    try {
      final page = await _session.diplomacyHistory(
        expectedRevision: initial.recipient.stamp.revision,
        counterpartPlayerId: pending.counterpartPlayerId,
        beforeOrdinal: pending.view?.earlierCursor,
      );
      final ready = current();
      if (ready == null) return;
      final view = _merge(
        page,
        pending.view,
        ready.recipient,
        pending.counterpartPlayerId,
      );
      publish(
        _withHistory(
          ready,
          DiplomacyHistoryState(
            counterpartPlayerId: pending.counterpartPlayerId,
            view: view,
          ),
        ),
      );
    } on DiplomacySessionException catch (error, stackTrace) {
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
      _diagnosticReporter(
        'unexpected_diplomacy_history_failure',
        error,
        stackTrace,
      );
      publish(_failure(ready, pending, DiplomacyFailureCode.requestFailed));
    }
  }

  void close({
    required DiplomacyStateReader readState,
    required DiplomacyStatePublisher publish,
  }) {
    final ready = readState();
    if (ready is GameSessionReady && ready.diplomacy.history != null) {
      publish(
        ready.withDiplomacy(ready.diplomacy.copyWith(clearHistory: true)),
      );
    }
  }
}

GameSessionReady? _current(
  GameSessionState state,
  GameSessionReady initial,
  DiplomacyHistoryState pending,
  bool disposed,
) =>
    !disposed &&
        state is GameSessionReady &&
        identical(state.diplomacy.history, pending) &&
        _identity(state.recipient) == _identity(initial.recipient)
    ? state
    : null;

GameSessionReady _sessionFailure(
  GameSessionReady ready,
  DiplomacyHistoryState pending,
  DiplomacySessionException error,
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
    final updated = ready.withRecipient(resynced);
    return updated.withDiplomacy(
      updated.diplomacy.copyWith(clearHistory: true),
    );
  }
  return _failure(
    ready,
    pending,
    error.code == 'invalid_session_protocol' || resynced != null
        ? DiplomacyFailureCode.responseIncompatible
        : DiplomacyFailureCode.requestFailed,
  );
}

GameSessionReady _failure(
  GameSessionReady ready,
  DiplomacyHistoryState pending,
  DiplomacyFailureCode code,
) => _withHistory(
  ready,
  DiplomacyHistoryState(
    counterpartPlayerId: pending.counterpartPlayerId,
    view: pending.view,
    failure: DiplomacyFailureView(code),
  ),
);

GameSessionReady _withHistory(
  GameSessionReady ready,
  DiplomacyHistoryState history,
) => ready.withDiplomacy(ready.diplomacy.copyWith(history: history));

(String, int, String, String, String) _identity(PlayerMapView value) => (
  value.actorPlayerId,
  value.stamp.revision,
  value.stamp.stateDigest,
  value.stamp.mapHash,
  value.stamp.rulesetHash,
);
