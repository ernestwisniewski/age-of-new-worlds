import '../read_model/city_view.dart';

enum CityFailureCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
  rejected,
}

enum CityManagementMode { workedHexes, expansion }

/// Difference in the city's per-turn output after one confirmed manual toggle.
final class CityWorkedChange {
  const CityWorkedChange({
    required this.pinned,
    required this.food,
    required this.production,
    required this.gold,
    required this.science,
    required this.defense,
  });

  final bool pinned;
  final int food;
  final int production;
  final int gold;
  final int science;
  final int defense;
}

final class CityFailureView {
  const CityFailureView(this.code) : rejectionCode = null;

  const CityFailureView.rejected(this.rejectionCode)
    : code = CityFailureCode.rejected;

  final CityFailureCode code;
  final CityRejectionCodeView? rejectionCode;
}

final class CityState {
  const CityState({
    this.cityId,
    this.founderUnitId,
    this.loading = false,
    this.correlationId = 0,
    this.inspection,
    this.foundingOptions,
    this.managementMode,
    this.workedChange,
    this.inFlightAction,
    this.failure,
  });

  const CityState.loadingCity(
    String cityId, {
    CityManagementMode? managementMode,
  }) : this(cityId: cityId, loading: true, managementMode: managementMode);

  const CityState.loadingFounding(String founderUnitId)
    : this(founderUnitId: founderUnitId, loading: true);

  final String? cityId;
  final String? founderUnitId;
  final bool loading;
  final int correlationId;
  final CityInspectionView? inspection;
  final CityFoundingOptionsView? foundingOptions;
  List<({int col, int row})> get foundingSelection =>
      foundingOptions?.selectedControlledHexes ?? const [];
  final CityManagementMode? managementMode;
  final CityWorkedChange? workedChange;
  final CityActionView? inFlightAction;
  final CityFailureView? failure;

  bool get commandPending => inFlightAction != null;

  CityState copyWith({
    bool? loading,
    int? correlationId,
    CityInspectionView? inspection,
    bool clearInspection = false,
    CityFoundingOptionsView? foundingOptions,
    bool clearFoundingOptions = false,
    CityManagementMode? managementMode,
    bool clearManagementMode = false,
    CityWorkedChange? workedChange,
    CityActionView? inFlightAction,
    bool clearInFlightAction = false,
    CityFailureView? failure,
    bool clearFailure = false,
  }) => CityState(
    cityId: cityId,
    founderUnitId: founderUnitId,
    loading: loading ?? this.loading,
    correlationId: correlationId ?? this.correlationId,
    inspection: clearInspection ? null : inspection ?? this.inspection,
    foundingOptions: clearFoundingOptions
        ? null
        : foundingOptions ?? this.foundingOptions,
    managementMode: clearManagementMode
        ? null
        : managementMode ?? this.managementMode,
    // Feedback belongs only to the refreshed inspection that produced it.
    // The next city transition (another command, reload or mode change) clears it.
    workedChange: workedChange,
    inFlightAction: clearInFlightAction
        ? null
        : inFlightAction ?? this.inFlightAction,
    failure: clearFailure ? null : failure ?? this.failure,
  );
}
