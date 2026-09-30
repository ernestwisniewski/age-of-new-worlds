import '../read_model/pending_turn_actions_view.dart';
import '../read_model/turn_command_view.dart';

enum TurnFailureViewCode {
  sessionUnavailable,
  responseIncompatible,
  requestFailed,
}

final class TurnActionFailureView {
  const TurnActionFailureView.transport(this.code) : rejectionCode = null;

  const TurnActionFailureView.rejected(this.rejectionCode) : code = null;

  final TurnFailureViewCode? code;
  final TurnRejectionCodeView? rejectionCode;
}

final class TurnActionState {
  const TurnActionState({
    this.correlationId = 0,
    this.inFlight = false,
    this.failure,
    this.pendingWork = const TurnWorkState(),
  });

  final int correlationId;
  final bool inFlight;
  final TurnActionFailureView? failure;
  final TurnWorkState pendingWork;

  TurnActionState copyWith({
    int? correlationId,
    bool? inFlight,
    TurnActionFailureView? failure,
    bool clearFailure = false,
    TurnWorkState? pendingWork,
  }) => TurnActionState(
    correlationId: correlationId ?? this.correlationId,
    inFlight: inFlight ?? this.inFlight,
    failure: clearFailure ? null : failure ?? this.failure,
    pendingWork: pendingWork ?? this.pendingWork,
  );
}

/// A cache of engine-owned turn work, bound to the current recipient stamp.
final class TurnWorkState {
  const TurnWorkState({
    this.queryCorrelationId = 0,
    this.loading = false,
    this.view,
    this.failure,
  });

  final int queryCorrelationId;
  final bool loading;
  final PendingTurnActionsView? view;
  final TurnActionFailureView? failure;
}
