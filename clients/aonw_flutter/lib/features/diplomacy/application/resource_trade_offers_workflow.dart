import '../../map/application/game_session_state.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/resource_trade_offers_view.dart';
import 'diplomacy_session_port.dart';
import 'diplomacy_state.dart';
import 'diplomacy_workflow.dart';
import 'resource_trade_offers_state.dart';

final class ResourceTradeOffersWorkflow {
  ResourceTradeOffersWorkflow({
    required DiplomacySessionPort session,
    required DiplomacyDiagnosticReporter diagnosticReporter,
  }) : _session = session,
       _diagnosticReporter = diagnosticReporter;
  final DiplomacySessionPort _session;
  final DiplomacyDiagnosticReporter _diagnosticReporter;

  Future<void> inspect({
    required String counterpartPlayerId,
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
    final pending = ResourceTradeOffersState(
      counterpartPlayerId: counterpartPlayerId,
      loading: true,
    );
    publish(_withOffers(initial, pending));
    await _fetch(initial, pending, readState, publish, isDisposed);
  }

  Future<void> _fetch(
    GameSessionReady initial,
    ResourceTradeOffersState pending,
    DiplomacyStateReader readState,
    DiplomacyStatePublisher publish,
    DiplomacyDisposed isDisposed,
  ) async {
    GameSessionReady? current() =>
        _current(readState(), initial, pending, isDisposed());
    try {
      final page = await _session.resourceTradeOffers(
        expectedRevision: initial.recipient.stamp.revision,
        counterpartPlayerId: pending.counterpartPlayerId,
      );
      final ready = current();
      if (ready == null) return;
      _validateOffers(page, ready.recipient.stamp, pending.counterpartPlayerId);
      publish(
        _withOffers(
          ready,
          ResourceTradeOffersState(
            counterpartPlayerId: pending.counterpartPlayerId,
            view: page,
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
        'unexpected_resource_trade_offers_failure',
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
    if (ready is GameSessionReady && ready.diplomacy.tradeOffers != null) {
      publish(
        ready.withDiplomacy(ready.diplomacy.copyWith(clearTradeOffers: true)),
      );
    }
  }
}

GameSessionReady? _current(
  GameSessionState state,
  GameSessionReady initial,
  ResourceTradeOffersState pending,
  bool disposed,
) =>
    !disposed &&
        state is GameSessionReady &&
        identical(state.diplomacy.tradeOffers, pending) &&
        _identity(state.recipient) == _identity(initial.recipient)
    ? state
    : null;

GameSessionReady _sessionFailure(
  GameSessionReady ready,
  ResourceTradeOffersState pending,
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
      updated.diplomacy.copyWith(clearTradeOffers: true),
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
  ResourceTradeOffersState pending,
  DiplomacyFailureCode code,
) => _withOffers(
  ready,
  ResourceTradeOffersState(
    counterpartPlayerId: pending.counterpartPlayerId,
    view: pending.view,
    failure: DiplomacyFailureView(code),
  ),
);

GameSessionReady _withOffers(
  GameSessionReady ready,
  ResourceTradeOffersState tradeOffers,
) => ready.withDiplomacy(ready.diplomacy.copyWith(tradeOffers: tradeOffers));

(String, int, String, String, String) _identity(PlayerMapView value) => (
  value.actorPlayerId,
  value.stamp.revision,
  value.stamp.stateDigest,
  value.stamp.mapHash,
  value.stamp.rulesetHash,
);

void _validateOffers(
  ResourceTradeOffersView page,
  SessionStampView expected,
  String counterpartPlayerId,
) {
  final stamp = page.stamp;
  if ((
        stamp.revision,
        stamp.stateDigest,
        stamp.mapHash,
        stamp.rulesetHash,
        page.counterpartPlayerId,
      ) !=
      (
        expected.revision,
        expected.stateDigest,
        expected.mapHash,
        expected.rulesetHash,
        counterpartPlayerId,
      )) {
    throw const DiplomacySessionException(
      code: 'invalid_session_protocol',
      message: 'The resource trade offers no longer match this recipient.',
    );
  }
}
