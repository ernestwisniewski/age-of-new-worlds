import '../../map/read_model/player_map_view.dart';
import '../../workers/application/worker_session_port.dart';
import '../../workers/read_model/worker_view.dart';
import '../read_model/unit_action_options_view.dart';
import '../read_model/unit_action_view.dart';
import 'action_deck_state.dart';
import 'unit_action_session_port.dart';

part 'unit_action_worker_cancel_runner.dart';

typedef UnitActionDiagnosticReporter =
    void Function(String code, Object error, StackTrace stackTrace);
typedef UnitActionCompletionGuard = bool Function(PlayerMapView? resynced);

final class UnitActionCommandCompletion {
  const UnitActionCommandCompletion.completed(this.result)
    : failure = null,
      resyncedPlayer = null;

  const UnitActionCommandCompletion.failed(this.failure, {this.resyncedPlayer})
    : result = null;

  final UnitActionResultView? result;
  final UnitActionFailure? failure;
  final PlayerMapView? resyncedPlayer;
}

final class UnitActionCommandRunner {
  const UnitActionCommandRunner({
    required UnitActionSessionPort session,
    required UnitActionDiagnosticReporter diagnosticReporter,
    WorkerSessionPort? workerSession,
  }) : _session = session,
       _workerSession = workerSession,
       _diagnosticReporter = diagnosticReporter;

  final UnitActionSessionPort _session;
  final WorkerSessionPort? _workerSession;
  final UnitActionDiagnosticReporter _diagnosticReporter;

  Future<UnitActionCommandCompletion> execute({
    required int expectedRevision,
    required String unitId,
    required UnitActionKindView action,
    UnitActionCompletionGuard? isCurrent,
    ActiveUnitOrderCancelCommandView? cancellationCommand,
  }) async {
    if (cancellationCommand != null &&
        cancellationCommand != ActiveUnitOrderCancelCommandView.unitCancel) {
      return _cancelWorkerOrder(
        expectedRevision: expectedRevision,
        unitId: unitId,
        command: cancellationCommand,
        isCurrent: isCurrent,
      );
    }
    try {
      final result = await _session.executeUnitAction(
        expectedRevision: expectedRevision,
        unitId: unitId,
        action: action,
      );
      return UnitActionCommandCompletion.completed(result);
    } on UnitActionSessionException catch (error, stackTrace) {
      final cause = error.diagnosticCause;
      if (cause != null && (isCurrent?.call(error.resyncedPlayer) ?? true)) {
        _diagnosticReporter(
          error.code,
          cause,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
      return UnitActionCommandCompletion.failed(
        UnitActionFailure(_failureCode(error.code)),
        resyncedPlayer: error.resyncedPlayer,
      );
    } on Object catch (error, stackTrace) {
      if (isCurrent?.call(null) ?? true) {
        _diagnosticReporter(
          'unexpected_unit_action_failure',
          error,
          stackTrace,
        );
      }
      return const UnitActionCommandCompletion.failed(
        UnitActionFailure(UnitActionFailureViewCode.requestFailed),
      );
    }
  }
}

UnitActionFailureViewCode _failureCode(String code) => switch (code) {
  'session_not_open' => UnitActionFailureViewCode.sessionUnavailable,
  'invalid_session_protocol' ||
  'recipient_resynchronized' => UnitActionFailureViewCode.responseIncompatible,
  _ => UnitActionFailureViewCode.requestFailed,
};
