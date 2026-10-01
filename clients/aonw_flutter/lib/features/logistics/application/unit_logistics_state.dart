import '../read_model/unit_logistics_view.dart';
import 'merchant_selection_intent.dart';

export 'merchant_order_cancellation_intent.dart';
export 'merchant_selection_intent.dart';
export 'merchant_selection_start_intent.dart';

enum UnitLogisticsFailureCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
  rejected,
}

final class UnitLogisticsFailureView {
  const UnitLogisticsFailureView(this.code) : rejectionCode = null;

  const UnitLogisticsFailureView.rejected(this.rejectionCode)
    : code = UnitLogisticsFailureCode.rejected;

  final UnitLogisticsFailureCode code;
  final UnitLogisticsRejectionCodeView? rejectionCode;
}

final class UnitLogisticsState {
  const UnitLogisticsState({
    required this.unitId,
    this.loading = false,
    this.correlationId = 0,
    this.queryCorrelationId = 0,
    this.options,
    this.inFlightAction,
    this.failure,
    this.merchantSelection,
  });

  const UnitLogisticsState.loading(String unitId)
    : this(unitId: unitId, loading: true);

  final String unitId;
  final bool loading;
  final int correlationId;
  final int queryCorrelationId;
  final UnitLogisticsOptionsView? options;
  final UnitLogisticsActionView? inFlightAction;
  final UnitLogisticsFailureView? failure;
  final MerchantSelectionIntent? merchantSelection;

  bool get commandPending => inFlightAction != null;

  UnitLogisticsState copyWith({
    bool? loading,
    int? correlationId,
    int? queryCorrelationId,
    UnitLogisticsOptionsView? options,
    bool clearOptions = false,
    UnitLogisticsActionView? inFlightAction,
    bool clearInFlightAction = false,
    UnitLogisticsFailureView? failure,
    bool clearFailure = false,
    MerchantSelectionIntent? merchantSelection,
    bool clearMerchantSelection = false,
  }) => UnitLogisticsState(
    unitId: unitId,
    loading: loading ?? this.loading,
    correlationId: correlationId ?? this.correlationId,
    queryCorrelationId: queryCorrelationId ?? this.queryCorrelationId,
    options: clearOptions ? null : options ?? this.options,
    inFlightAction: clearInFlightAction
        ? null
        : inFlightAction ?? this.inFlightAction,
    failure: clearFailure ? null : failure ?? this.failure,
    merchantSelection: clearOptions || clearMerchantSelection
        ? null
        : merchantSelection ?? this.merchantSelection,
  );
}
