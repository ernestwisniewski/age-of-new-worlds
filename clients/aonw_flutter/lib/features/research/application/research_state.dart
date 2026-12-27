import '../../map/read_model/player_map_view.dart';
import '../read_model/research_view.dart';

enum ResearchFailureCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
  rejected,
}

final class ResearchFailureView {
  const ResearchFailureView(this.code) : rejectionCode = null;

  const ResearchFailureView.rejected(this.rejectionCode)
    : code = ResearchFailureCode.rejected;

  final ResearchFailureCode code;
  final ResearchRejectionCodeView? rejectionCode;
}

final class ResearchState {
  const ResearchState({
    this.loading = false,
    this.requestedRevision,
    this.options,
    this.correlationId = 0,
    this.inFlightTechnology,
    this.cancellingSelection = false,
    this.failure,
  });

  const ResearchState.loading(int revision)
    : loading = true,
      requestedRevision = revision,
      options = null,
      correlationId = 0,
      inFlightTechnology = null,
      cancellingSelection = false,
      failure = null;

  final bool loading;
  final int? requestedRevision;
  final ResearchOptionsView? options;
  final int correlationId;
  final TechnologyIdView? inFlightTechnology;
  final bool cancellingSelection;
  final ResearchFailureView? failure;

  bool get commandPending => inFlightTechnology != null || cancellingSelection;

  /// Inspection includes locked and completed technologies. Only the engine's
  /// availability determines which ones can be selected for research.
  List<ResearchOptionView> stabilityOptions(PlayerMapView player) {
    final catalog = options;
    if (loading ||
        failure != null ||
        commandPending ||
        catalog == null ||
        catalog.playerId != player.actorPlayerId ||
        !catalog.stamp.matches(player.stamp) ||
        (requestedRevision != null &&
            requestedRevision != player.stamp.revision)) {
      return const [];
    }
    final rows = catalog.options
        .where((option) => _orderTechnologies.contains(option.technology))
        .toList();
    rows.sort(_compareStabilityOptions);
    return List.unmodifiable(rows);
  }

  ResearchState copyWith({
    bool? loading,
    int? requestedRevision,
    ResearchOptionsView? options,
    bool clearOptions = false,
    int? correlationId,
    TechnologyIdView? inFlightTechnology,
    bool clearInFlightTechnology = false,
    bool? cancellingSelection,
    ResearchFailureView? failure,
    bool clearFailure = false,
  }) => ResearchState(
    loading: loading ?? this.loading,
    requestedRevision: requestedRevision ?? this.requestedRevision,
    options: clearOptions ? null : options ?? this.options,
    correlationId: correlationId ?? this.correlationId,
    inFlightTechnology: clearInFlightTechnology
        ? null
        : inFlightTechnology ?? this.inFlightTechnology,
    cancellingSelection: cancellingSelection ?? this.cancellingSelection,
    failure: clearFailure ? null : failure ?? this.failure,
  );
}

// Keep the order of the engine's ORDER_TECHNOLOGIES for equal availability.
const _orderTechnologies = [
  TechnologyIdView.law,
  TechnologyIdView.civilService,
  TechnologyIdView.administration,
];

int _compareStabilityOptions(ResearchOptionView a, ResearchOptionView b) {
  int priority(TechnologyAvailabilityView status) => switch (status) {
    TechnologyAvailabilityView.available => 0,
    TechnologyAvailabilityView.active => 1,
    TechnologyAvailabilityView.lockedByPrerequisites ||
    TechnologyAvailabilityView.lockedByTechnology => 2,
    TechnologyAvailabilityView.unlocked => 3,
  };
  final order = priority(a.availability).compareTo(priority(b.availability));
  if (order != 0) return order;
  return _orderTechnologies
      .indexOf(a.technology)
      .compareTo(_orderTechnologies.indexOf(b.technology));
}
