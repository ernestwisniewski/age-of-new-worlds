part of 'unit_logistics_workflow.dart';

final class _UnitLogisticsOptionsLoader {
  _UnitLogisticsOptionsLoader(this._session, this._diagnosticReporter);

  final UnitLogisticsSessionPort _session;
  final LogisticsDiagnosticReporter _diagnosticReporter;
  var _requestId = 0;
  _LogisticsQuery? _query;

  void invalidate() {
    _requestId += 1;
    _query = null;
  }

  void load({
    required String unitId,
    required LogisticsStateReader readState,
    required LogisticsStatePublisher publish,
    required LogisticsScopeReader readScope,
    required LogisticsDisposed isDisposed,
  }) {
    if (isDisposed()) return;
    final current = _selected(readState(), unitId);
    if (current == null || _logisticsQueriesSuspended(current)) return;
    final logistics = current.interaction.unitLogistics!;
    if (logistics.commandPending) return;
    final scope = readScope();
    if (_query?.matches(current, scope) == true &&
        (logistics.loading || logistics.options != null)) {
      return;
    }
    final query = _LogisticsQuery(
      ++_requestId,
      unitId,
      scope,
      current.recipient,
    );
    _query = query;
    publish(
      current.withInteraction(
        current.interaction.copyWith(
          unitLogistics: logistics.copyWith(
            queryCorrelationId: query.id,
            loading: true,
            clearOptions: true,
          ),
        ),
      ),
    );
    GameSessionReady? active() {
      if (isDisposed() || query.id != _requestId) return null;
      final selected = _selected(readState(), unitId);
      if (selected == null || _logisticsQueriesSuspended(selected)) return null;
      if (selected.interaction.unitLogistics!.commandPending) return null;
      return query.matches(selected, readScope()) ? selected : null;
    }

    unawaited(_load(query, active, publish));
  }

  Future<void> _load(
    _LogisticsQuery query,
    GameSessionReady? Function() active,
    LogisticsStatePublisher publish,
  ) async {
    if (active() == null) {
      if (identical(_query, query)) _query = null;
      return;
    }
    try {
      final options = await _session.unitLogisticsOptions(
        expectedRevision: query.stamp.revision,
        unitId: query.unitId,
      );
      _publishOptions(active(), query, options, publish);
    } on UnitLogisticsSessionException catch (error, stackTrace) {
      _sessionFailure(active(), error, stackTrace, publish);
    } on FormatException catch (error, stackTrace) {
      _failure(
        active(),
        'invalid_unit_logistics_options',
        error,
        stackTrace,
        UnitLogisticsFailureCode.responseIncompatible,
        publish,
      );
    } on Object catch (error, stackTrace) {
      _failure(
        active(),
        'unexpected_unit_logistics_failure',
        error,
        stackTrace,
        UnitLogisticsFailureCode.requestFailed,
        publish,
      );
    }
  }

  void _sessionFailure(
    GameSessionReady? current,
    UnitLogisticsSessionException error,
    StackTrace stackTrace,
    LogisticsStatePublisher publish,
  ) {
    if (current == null) return;
    final cause = error.diagnosticCause;
    if (cause != null) {
      _diagnosticReporter(
        error.code,
        cause,
        error.diagnosticStackTrace ?? stackTrace,
      );
    }
    publish(_logisticsQueryFailure(current, _failureCode(error.code)));
  }

  void _failure(
    GameSessionReady? current,
    String diagnosticCode,
    Object error,
    StackTrace stackTrace,
    UnitLogisticsFailureCode code,
    LogisticsStatePublisher publish,
  ) {
    if (current == null) return;
    _diagnosticReporter(diagnosticCode, error, stackTrace);
    publish(_logisticsQueryFailure(current, code));
  }
}

void _publishOptions(
  GameSessionReady? current,
  _LogisticsQuery query,
  UnitLogisticsOptionsView options,
  LogisticsStatePublisher publish,
) {
  if (current == null) return;
  if (options.unitId != query.unitId ||
      !_sameLogisticsStamp(options.stamp, query.stamp)) {
    throw const FormatException('Logistics options do not match selection.');
  }
  publish(
    current.withInteraction(
      current.interaction.copyWith(
        unitLogistics: current.interaction.unitLogistics!.copyWith(
          loading: false,
          options: options,
          clearFailure: true,
        ),
      ),
    ),
  );
}

final class _LogisticsQuery {
  _LogisticsQuery(this.id, this.unitId, this.scope, PlayerMapView recipient)
    : actor = recipient.actorPlayerId,
      stamp = recipient.stamp;

  final int id;
  final String unitId;
  final Object? scope;
  final String actor;
  final SessionStampView stamp;

  bool matches(GameSessionReady current, Object? currentScope) =>
      scope == currentScope &&
      current.recipient.actorPlayerId == actor &&
      current.interaction.unitLogistics?.queryCorrelationId == id &&
      _sameLogisticsStamp(current.recipient.stamp, stamp);
}

bool _logisticsQueriesSuspended(GameSessionReady state) =>
    state.localAiTurn.inFlight ||
    state.commandFrame != null ||
    state.turnAction.inFlight ||
    state.research.commandPending ||
    state.diplomacy.commandPending ||
    _logisticsOtherCommandPending(state.interaction);

bool _sameLogisticsStamp(SessionStampView left, SessionStampView right) =>
    left.revision == right.revision &&
    left.stateDigest == right.stateDigest &&
    left.mapHash == right.mapHash &&
    left.rulesetHash == right.rulesetHash;

GameSessionReady _logisticsQueryFailure(
  GameSessionReady current,
  UnitLogisticsFailureCode code,
) => current.withInteraction(
  current.interaction.copyWith(
    unitLogistics: current.interaction.unitLogistics!.copyWith(
      loading: false,
      clearOptions: true,
      failure: UnitLogisticsFailureView(code),
    ),
  ),
);
