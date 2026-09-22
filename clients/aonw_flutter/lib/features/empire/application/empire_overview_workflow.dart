import '../../map/application/game_session_state.dart';
import '../../map/read_model/player_map_view.dart';
import 'empire_overview_session_port.dart';
import 'empire_overview_state.dart';

typedef EmpireOverviewStateReader = GameSessionState Function();
typedef EmpireOverviewStatePublisher = void Function(GameSessionReady value);
typedef EmpireOverviewDisposed = bool Function();
typedef EmpireOverviewDiagnosticReporter =
    void Function(String code, Object error, StackTrace stackTrace);

final class EmpireOverviewWorkflow {
  EmpireOverviewWorkflow({
    required EmpireOverviewSessionPort session,
    required EmpireOverviewDiagnosticReporter diagnosticReporter,
  }) : _session = session,
       _diagnosticReporter = diagnosticReporter;
  final EmpireOverviewSessionPort _session;
  final EmpireOverviewDiagnosticReporter _diagnosticReporter;
  var _requestId = 0;

  Future<void> inspect({
    required EmpireOverviewStateReader readState,
    required EmpireOverviewStatePublisher publish,
    required EmpireOverviewDisposed isDisposed,
  }) async {
    final initial = _loadable(readState(), isDisposed());
    if (initial == null) return;
    final requestId = ++_requestId;
    final pending = EmpireOverviewLoading();
    publish(initial.withEmpireOverview(pending));
    GameSessionReady? current() => _current(
      readState(),
      initial,
      pending,
      isDisposed() || requestId != _requestId,
    );
    try {
      final view = await _session.empireOverview(
        expectedRevision: initial.recipient.stamp.revision,
      );
      final ready = current();
      if (ready == null) return;
      if (!_sameStamp(view.stamp, ready.recipient.stamp)) {
        throw const EmpireOverviewSessionException(
          code: 'invalid_session_protocol',
          message: 'The inspected empire state is stale.',
        );
      }
      publish(ready.withEmpireOverview(EmpireOverviewReady(view)));
    } on EmpireOverviewSessionException catch (error, stackTrace) {
      final ready = current();
      if (ready == null) return;
      if (error.diagnosticCause != null) {
        _diagnosticReporter(
          error.code,
          error.diagnosticCause!,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
      publish(_sessionFailure(ready, error));
    } on Object catch (error, stackTrace) {
      final ready = current();
      if (ready == null) return;
      _diagnosticReporter(
        'unexpected_empire_overview_failure',
        error,
        stackTrace,
      );
      publish(
        ready.withEmpireOverview(
          EmpireOverviewFailure(EmpireOverviewFailureCode.requestFailed),
        ),
      );
    }
  }

  void close({
    required EmpireOverviewStateReader readState,
    required EmpireOverviewStatePublisher publish,
  }) {
    _requestId += 1;
    final ready = readState();
    if (ready is GameSessionReady && ready.empireOverview != null) {
      publish(ready.withEmpireOverview(null));
    }
  }
}

GameSessionReady? _current(
  GameSessionState state,
  GameSessionReady initial,
  EmpireOverviewLoading pending,
  bool disposed,
) {
  if (disposed ||
      state is! GameSessionReady ||
      !identical(state.empireOverview, pending)) {
    return null;
  }
  if ((
            state.scene.map.mapId,
            state.scene.map.contentHash,
            state.recipient.actorPlayerId,
          ) !=
          (
            initial.scene.map.mapId,
            initial.scene.map.contentHash,
            initial.recipient.actorPlayerId,
          ) ||
      !_sameStamp(state.recipient.stamp, initial.recipient.stamp)) {
    return null;
  }
  return state;
}

bool _sameStamp(SessionStampView first, SessionStampView last) =>
    (first.revision, first.stateDigest, first.mapHash, first.rulesetHash) ==
    (last.revision, last.stateDigest, last.mapHash, last.rulesetHash);

GameSessionReady _sessionFailure(
  GameSessionReady ready,
  EmpireOverviewSessionException error,
) {
  final resynced = error.resyncedPlayer;
  if (resynced != null) {
    if ((
          resynced.actorPlayerId,
          resynced.stamp.mapHash,
          resynced.stamp.rulesetHash,
        ) !=
        (
          ready.recipient.actorPlayerId,
          ready.recipient.stamp.mapHash,
          ready.recipient.stamp.rulesetHash,
        )) {
      return ready.withEmpireOverview(
        EmpireOverviewFailure(EmpireOverviewFailureCode.responseIncompatible),
      );
    }
    return ready.withRecipient(resynced).withEmpireOverview(null);
  }
  final code = switch (error.code) {
    'invalid_session_protocol' =>
      EmpireOverviewFailureCode.responseIncompatible,
    'session_not_open' ||
    'session_superseded' => EmpireOverviewFailureCode.sessionUnavailable,
    _ => EmpireOverviewFailureCode.requestFailed,
  };
  return ready.withEmpireOverview(EmpireOverviewFailure(code));
}

GameSessionReady? _loadable(GameSessionState state, bool disposed) {
  if (disposed || state is! GameSessionReady) {
    return null;
  }
  return state;
}
