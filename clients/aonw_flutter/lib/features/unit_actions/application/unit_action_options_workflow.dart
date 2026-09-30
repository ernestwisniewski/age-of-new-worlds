import 'dart:async';

import '../../map/application/game_session_state.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/unit_action_options_view.dart';
import 'action_deck_state.dart';
import 'unit_action_command_runner.dart';
import 'unit_action_session_port.dart';

typedef UnitOptionsStateReader = GameSessionState Function();
typedef UnitOptionsPublisher = void Function(GameSessionReady value);
typedef UnitOptionsScopeReader = Object? Function();

/// Queries only the selected unit. Results expire with their full recipient stamp.
final class UnitActionOptionsWorkflow {
  UnitActionOptionsWorkflow({
    required UnitActionSessionPort session,
    required UnitActionDiagnosticReporter diagnosticReporter,
  }) : _session = session,
       _diagnosticReporter = diagnosticReporter;

  final UnitActionSessionPort _session;
  final UnitActionDiagnosticReporter _diagnosticReporter;
  var _requestId = 0;

  void invalidate() => _requestId += 1;

  void load({
    required String unitId,
    required UnitOptionsStateReader readState,
    required UnitOptionsPublisher publish,
    required UnitOptionsScopeReader readScope,
    required bool Function() isDisposed,
  }) {
    final current = _selected(readState(), unitId);
    if (current == null) return;
    final requestId = ++_requestId;
    final scope = readScope();
    final actor = current.recipient.actorPlayerId;
    final stamp = current.recipient.stamp;
    publish(
      current.withInteraction(
        current.interaction.copyWith(
          actionDeck: current.interaction.actionDeck!.copyWith(
            queryCorrelationId: requestId,
            loading: true,
            clearOptions: true,
            clearQueryFailure: true,
          ),
        ),
      ),
    );
    GameSessionReady? active() {
      if (isDisposed() || requestId != _requestId || scope != readScope()) {
        return null;
      }
      final selected = _selected(readState(), unitId);
      if (selected?.interaction.actionDeck?.queryCorrelationId != requestId ||
          selected?.recipient.actorPlayerId != actor) {
        return null;
      }
      return _sameStamp(selected!.recipient.stamp, stamp) ? selected : null;
    }

    unawaited(_load(unitId, stamp, active, publish));
  }

  Future<void> _load(
    String unitId,
    SessionStampView stamp,
    GameSessionReady? Function() active,
    UnitOptionsPublisher publish,
  ) async {
    try {
      final options = await _session.unitActionOptions(
        expectedRevision: stamp.revision,
        unitId: unitId,
      );
      final current = active();
      if (current == null) return;
      _validateResult(options, unitId, stamp);
      publish(
        current.withInteraction(
          current.interaction.copyWith(
            actionDeck: current.interaction.actionDeck!.copyWith(
              options: options,
              loading: false,
              clearQueryFailure: true,
            ),
          ),
        ),
      );
    } on UnitActionSessionException catch (error, stackTrace) {
      final current = active();
      if (current == null) return;
      final cause = error.diagnosticCause;
      if (cause != null) {
        _diagnosticReporter(
          error.code,
          cause,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
      publish(_failure(current, _failureCode(error.code)));
    } on FormatException catch (error, stackTrace) {
      final current = active();
      if (current == null) return;
      _diagnosticReporter('invalid_unit_action_options', error, stackTrace);
      publish(
        _failure(current, UnitActionFailureViewCode.responseIncompatible),
      );
    } on Object catch (error, stackTrace) {
      final current = active();
      if (current == null) return;
      _diagnosticReporter('unexpected_unit_action_options', error, stackTrace);
      publish(_failure(current, UnitActionFailureViewCode.requestFailed));
    }
  }
}

GameSessionReady? _selected(GameSessionState state, String unitId) {
  if (state is! GameSessionReady) return null;
  if (state.localAiTurn.inFlight || state.commandFrame != null) return null;
  final interaction = state.interaction;
  if (interaction.selectedUnitId != unitId ||
      interaction.actionDeck?.unitId != unitId ||
      state.recipient.controlledUnitById(unitId) == null) {
    return null;
  }
  return state;
}

bool _sameStamp(SessionStampView left, SessionStampView right) =>
    left.revision == right.revision &&
    left.stateDigest == right.stateDigest &&
    left.mapHash == right.mapHash &&
    left.rulesetHash == right.rulesetHash;

void _validateResult(
  UnitActionOptionsView options,
  String unitId,
  SessionStampView stamp,
) {
  if (options.unitId != unitId || !_sameStamp(options.stamp, stamp)) {
    throw const FormatException('Unit action options do not match selection.');
  }
}

GameSessionReady _failure(
  GameSessionReady current,
  UnitActionFailureViewCode code,
) => current.withInteraction(
  current.interaction.copyWith(
    actionDeck: current.interaction.actionDeck!.copyWith(
      loading: false,
      clearOptions: true,
      queryFailure: UnitActionFailure(code),
    ),
  ),
);

UnitActionFailureViewCode _failureCode(String code) => switch (code) {
  'session_not_open' => UnitActionFailureViewCode.sessionUnavailable,
  'invalid_session_protocol' => UnitActionFailureViewCode.responseIncompatible,
  _ => UnitActionFailureViewCode.requestFailed,
};
