part of 'map_coordinator.dart';

extension MapCoordinatorObjectInspection on MapCoordinator {
  void inspectFieldImprovement(MapHexCoordinate coordinate) {
    final current = _inspectableHex(coordinate);
    if (current == null) return;
    final improvement = current.recipient.fieldImprovementAt(coordinate);
    if (improvement == null) return;
    _setState(
      current.withInspection(FieldImprovementInspectionReady(improvement)),
    );
  }

  void inspectArtifact(MapHexCoordinate coordinate, String artifactId) {
    final current = _inspectableHex(coordinate);
    if (current == null ||
        current.recipient.fog.visibilityAt(coordinate) !=
            MapFogVisibilityView.visible) {
      return;
    }
    final artifact = current.recipient.artifactById(artifactId);
    if (artifact == null) return;
    final location = artifact.location;
    final disclosedCoordinate = switch (location) {
      MapArtifactLocationView(:final coordinate) => coordinate,
      ExcavationArtifactLocationView(:final coordinate) => coordinate,
      _ => null,
    };
    if (disclosedCoordinate != coordinate) return;
    _setState(
      current.withInspection(ArtifactInspectionReady(coordinate, artifact)),
    );
  }

  void inspectObjective(MapHexCoordinate coordinate, String objectiveId) {
    final current = _inspectableHex(coordinate);
    if (current == null) return;
    final objective = current.scene.map.objectives
        .where((value) => value.id == objectiveId)
        .firstOrNull;
    if (objective == null || objective.coordinate != coordinate) return;
    _setState(current.withInspection(ObjectiveInspectionReady(objective)));
  }

  GameSessionReady? _inspectableHex(MapHexCoordinate coordinate) {
    final current = _state;
    if (!_inspectionActive() ||
        current is! GameSessionReady ||
        !current.scene.map.contains(coordinate) ||
        current.recipient.fog.visibilityAt(coordinate) ==
            MapFogVisibilityView.hidden) {
      return null;
    }
    return current;
  }
}
