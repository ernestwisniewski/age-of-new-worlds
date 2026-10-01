import '../../workers/read_model/worker_view.dart';
import '../read_model/unit_action_options_view.dart';
import '../read_model/unit_action_view.dart';

enum UnitActionFailureViewCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
  rejected,
}

final class UnitActionFailure {
  const UnitActionFailure(this.code)
    : rejectionCode = null,
      workerRejectionCode = null;

  const UnitActionFailure.rejected(this.rejectionCode)
    : code = UnitActionFailureViewCode.rejected,
      workerRejectionCode = null;

  const UnitActionFailure.workerRejected(this.workerRejectionCode)
    : code = UnitActionFailureViewCode.rejected,
      rejectionCode = null;

  final UnitActionFailureViewCode code;
  final UnitActionRejectionCodeView? rejectionCode;
  final WorkerRejectionCodeView? workerRejectionCode;
}

final class ActionDeckViewState {
  const ActionDeckViewState({
    required this.unitId,
    this.correlationId = 0,
    this.inFlightAction,
    this.failure,
    this.options,
    this.loading = false,
    this.queryCorrelationId = 0,
    this.queryFailure,
  });

  final String unitId;
  final int correlationId;
  final UnitActionKindView? inFlightAction;
  final UnitActionFailure? failure;
  final UnitActionOptionsView? options;
  final bool loading;
  final int queryCorrelationId;
  final UnitActionFailure? queryFailure;

  bool get commandPending => inFlightAction != null;

  ActionDeckViewState copyWith({
    int? correlationId,
    UnitActionKindView? inFlightAction,
    bool clearInFlightAction = false,
    UnitActionFailure? failure,
    bool clearFailure = false,
    UnitActionOptionsView? options,
    bool clearOptions = false,
    bool? loading,
    int? queryCorrelationId,
    UnitActionFailure? queryFailure,
    bool clearQueryFailure = false,
  }) => ActionDeckViewState(
    unitId: unitId,
    correlationId: correlationId ?? this.correlationId,
    inFlightAction: clearInFlightAction
        ? null
        : inFlightAction ?? this.inFlightAction,
    failure: clearFailure ? null : failure ?? this.failure,
    options: clearOptions ? null : options ?? this.options,
    loading: loading ?? this.loading,
    queryCorrelationId: queryCorrelationId ?? this.queryCorrelationId,
    queryFailure: clearQueryFailure ? null : queryFailure ?? this.queryFailure,
  );
}
