import 'dart:async';

import '../../map/application/game_session_state.dart';
import '../../map/application/map_interaction_state.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/unit_logistics_view.dart';
import 'unit_logistics_options_freshness.dart';
import 'unit_logistics_session_port.dart';
import 'unit_logistics_state.dart';

part 'unit_logistics_options_loader.dart';
part 'unit_logistics_command_request.dart';
part 'unit_logistics_command_updates.dart';

typedef LogisticsStateReader = GameSessionState Function();
typedef LogisticsStatePublisher = void Function(GameSessionReady value);
typedef LogisticsDisposed = bool Function();
typedef LogisticsScopeReader = Object? Function();
typedef LogisticsDiagnosticReporter =
    void Function(String code, Object error, StackTrace stackTrace);

typedef _LogisticsCallbacks = ({
  LogisticsStateReader readState,
  LogisticsStatePublisher publish,
  LogisticsScopeReader readScope,
  LogisticsDisposed isDisposed,
});

final class UnitLogisticsWorkflow {
  UnitLogisticsWorkflow({
    required UnitLogisticsSessionPort session,
    required LogisticsDiagnosticReporter diagnosticReporter,
  }) : _session = session,
       _diagnosticReporter = diagnosticReporter,
       _optionsLoader = _UnitLogisticsOptionsLoader(
         session,
         diagnosticReporter,
       );

  final UnitLogisticsSessionPort _session;
  final LogisticsDiagnosticReporter _diagnosticReporter;
  final _UnitLogisticsOptionsLoader _optionsLoader;
  var _correlationId = 0;
  _LogisticsCommand? _command;

  void invalidate() {
    _optionsLoader.invalidate();
    _command = null;
  }

  void load({
    required String unitId,
    required LogisticsStateReader readState,
    required LogisticsStatePublisher publish,
    required LogisticsScopeReader readScope,
    required LogisticsDisposed isDisposed,
  }) => _optionsLoader.load(
    unitId: unitId,
    readState: readState,
    publish: publish,
    readScope: readScope,
    isDisposed: isDisposed,
  );

  void execute({
    required UnitLogisticsActionView action,
    required LogisticsStateReader readState,
    required LogisticsStatePublisher publish,
    required LogisticsScopeReader readScope,
    required LogisticsDisposed isDisposed,
  }) => unawaited(
    executeAndWait(
      action: action,
      readState: readState,
      publish: publish,
      readScope: readScope,
      isDisposed: isDisposed,
    ),
  );

  Future<bool> executeAndWait({
    required UnitLogisticsActionView action,
    required LogisticsStateReader readState,
    required LogisticsStatePublisher publish,
    required LogisticsScopeReader readScope,
    required LogisticsDisposed isDisposed,
    MapInteractionState? initialSelection,
  }) => _execute(action, (
    readState: readState,
    publish: publish,
    readScope: readScope,
    isDisposed: isDisposed,
  ), initialSelection);

  Future<bool> _execute(
    UnitLogisticsActionView action,
    _LogisticsCallbacks callbacks,
    MapInteractionState? initialSelection,
  ) async {
    if (callbacks.isDisposed()) return false;
    final state = callbacks.readState();
    final selected = state is GameSessionReady && initialSelection != null
        ? state.withInteraction(initialSelection)
        : state;
    final current = _executable(selected, action);
    if (current == null) return false;
    final request = _LogisticsCommand(
      ++_correlationId,
      action,
      callbacks.readScope(),
      current.recipient,
    );
    _command = request;
    callbacks.publish(_pending(current, action, request.id));
    if (_activeCommand(request, callbacks) == null) return false;
    try {
      final result = await _session.executeUnitLogistics(
        expectedRevision: request.stamp.revision,
        action: action,
      );
      return _handleResult(result, request, callbacks);
    } on UnitLogisticsSessionException catch (error, stackTrace) {
      _handleSessionFailure(error, stackTrace, request, callbacks);
    } on Object catch (error, stackTrace) {
      _handleUnexpectedFailure(error, stackTrace, request, callbacks);
    }
    return false;
  }

  bool _handleResult(
    UnitLogisticsCommandResultView result,
    _LogisticsCommand request,
    _LogisticsCallbacks callbacks,
  ) {
    final ready = _activeCommand(request, callbacks, accepted: result.player);
    if (ready == null) return false;
    if (!result.accepted) {
      callbacks.publish(_rejected(ready, result.rejectionCode!));
      return false;
    }
    if (!_validAcceptedLogisticsPlayer(result.player!, request)) {
      throw const FormatException(
        'Logistics result recipient is incompatible.',
      );
    }
    callbacks.publish(_accepted(ready, result.player!, request.action.unitId));
    if (callbacks.readScope() != request.scope) return true;
    load(
      unitId: request.action.unitId,
      readState: callbacks.readState,
      publish: callbacks.publish,
      readScope: callbacks.readScope,
      isDisposed: callbacks.isDisposed,
    );
    return true;
  }

  void _handleSessionFailure(
    UnitLogisticsSessionException error,
    StackTrace stackTrace,
    _LogisticsCommand request,
    _LogisticsCallbacks callbacks,
  ) {
    final ready = _activeCommand(request, callbacks);
    if (ready == null) return;
    final player = error.resyncedPlayer;
    if (player != null && !_validResyncedLogisticsPlayer(player, request)) {
      return;
    }
    _report(error, stackTrace);
    callbacks.publish(_commandFailure(ready, error));
  }

  void _handleUnexpectedFailure(
    Object error,
    StackTrace stackTrace,
    _LogisticsCommand request,
    _LogisticsCallbacks callbacks,
  ) {
    final ready = _activeCommand(request, callbacks);
    if (ready == null) return;
    _diagnosticReporter('unexpected_unit_logistics_failure', error, stackTrace);
    callbacks.publish(_unexpectedCommandFailure(ready));
  }

  void _report(UnitLogisticsSessionException error, StackTrace stackTrace) {
    final cause = error.diagnosticCause;
    if (cause != null) {
      _diagnosticReporter(
        error.code,
        cause,
        error.diagnosticStackTrace ?? stackTrace,
      );
    }
  }
}
