import '../../artifacts/read_model/artifact_view.dart';
import '../../workers/read_model/worker_view.dart';
import '../read_model/hex_inspection_view.dart';
import '../read_model/map_view.dart';
import '../read_model/player_map_view.dart';

sealed class HexInspectionState {
  const HexInspectionState(this.coordinate);
  final MapHexCoordinate coordinate;
}

final class HexInspectionLoading extends HexInspectionState {
  const HexInspectionLoading(super.coordinate);
}

final class HexInspectionReady extends HexInspectionState {
  HexInspectionReady(this.view) : super(view.coordinate);
  final HexInspectionView view;
}

final class HexInspectionFailure extends HexInspectionState {
  const HexInspectionFailure(super.coordinate, this.code);
  final HexInspectionFailureCode code;
}

final class HexStackInspectionReady extends HexInspectionState {
  const HexStackInspectionReady(super.coordinate);
}

/// An exact, disclosed map object, independent of the unit issuing commands.
sealed class HexObjectInspectionState extends HexInspectionState {
  const HexObjectInspectionState(super.coordinate);
}

final class UnitInspectionReady extends HexObjectInspectionState {
  UnitInspectionReady(this.unit) : super(unit.coordinate);

  final VisibleUnitView unit;
}

final class FieldImprovementInspectionReady extends HexObjectInspectionState {
  FieldImprovementInspectionReady(this.improvement)
    : super(improvement.coordinate);

  final FieldImprovementView improvement;
}

final class ArtifactInspectionReady extends HexObjectInspectionState {
  const ArtifactInspectionReady(super.coordinate, this.artifact);

  final WorldArtifactView artifact;
}

final class ObjectiveInspectionReady extends HexObjectInspectionState {
  ObjectiveInspectionReady(this.objective) : super(objective.coordinate);

  final MapObjectiveView objective;
}

enum HexInspectionFailureCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
}
