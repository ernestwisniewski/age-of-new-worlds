import '../read_model/diplomacy_view.dart';
import 'diplomacy_history_state.dart';

enum DiplomacyFailureCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
  rejected,
}

final class DiplomacyFailureView {
  const DiplomacyFailureView(this.code) : rejectionCode = null;

  const DiplomacyFailureView.rejected(this.rejectionCode)
    : code = DiplomacyFailureCode.rejected;

  final DiplomacyFailureCode code;
  final DiplomacyRejectionCodeView? rejectionCode;
}

final class DiplomacyState {
  const DiplomacyState({
    this.correlationId = 0,
    this.history,
    this.inFlightAction,
    this.failure,
  });

  final DiplomacyHistoryState? history;
  final int correlationId;
  final DiplomacyActionView? inFlightAction;
  final DiplomacyFailureView? failure;

  bool get commandPending => inFlightAction != null;

  DiplomacyState copyWith({
    int? correlationId,
    DiplomacyHistoryState? history,
    bool clearHistory = false,
    DiplomacyActionView? inFlightAction,
    bool clearInFlightAction = false,
    DiplomacyFailureView? failure,
    bool clearFailure = false,
  }) => DiplomacyState(
    correlationId: correlationId ?? this.correlationId,
    history: clearHistory ? null : history ?? this.history,
    inFlightAction: clearInFlightAction
        ? null
        : inFlightAction ?? this.inFlightAction,
    failure: clearFailure ? null : failure ?? this.failure,
  );
}
