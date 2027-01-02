part of 'protocol.dart';

/// Worker-specific request constructors for the strict client protocol.
abstract final class AonwWorkerRequest {
  static AonwClientRequest options({
    required int expectedRevision,
    required String unitId,
  }) => AonwClientRequest._({
    'type': 'query',
    'query': {
      'type': 'workerOptions',
      'expectedRevision': expectedRevision,
      'unitId': unitId,
    },
  });

  static AonwClientRequest selectImprovement({
    required int expectedRevision,
    required String unitId,
    required AonwFieldImprovementKind improvement,
  }) => _workerCommand('selectWorkerImprovement', expectedRevision, unitId, {
    'improvement': improvement.name,
  });

  static AonwClientRequest confirmImprovement({
    required int expectedRevision,
    required String unitId,
    AonwFieldImprovementKind? improvement,
  }) => _workerCommand('confirmWorkerImprovement', expectedRevision, unitId, {
    'improvement': improvement?.name,
  });

  static AonwClientRequest cancelJob({
    required int expectedRevision,
    required String unitId,
  }) => _workerCommand('cancelWorkerJob', expectedRevision, unitId);

  static AonwClientRequest assignToHex({
    required int expectedRevision,
    required String unitId,
  }) => _workerCommand('assignWorkerToHex', expectedRevision, unitId);

  static AonwClientRequest cancelAssignment({
    required int expectedRevision,
    required String unitId,
  }) => _workerCommand('cancelWorkerAssignment', expectedRevision, unitId);

  /// The host revalidates the worker and selects the route at this revision.
  static AonwClientRequest planImprovementRepair({
    required int expectedRevision,
    required String unitId,
    required AonwCoordinate target,
  }) {
    if (!target.isMapPosition) {
      throw ArgumentError.value(target, 'target', 'Invalid repair site.');
    }
    return _workerCommand('planImprovementRepair', expectedRevision, unitId, {
      'target': {'col': target.col, 'row': target.row},
    });
  }

  /// New bypasses report interruptions. Omit the flag for ordinary roads,
  /// or pass false to reproduce a legacy bypass command.
  static AonwClientRequest buildRoad({
    required int expectedRevision,
    required String unitId,
    String? destination,
    AonwCoordinate? bypass,
    AonwCoordinate? repair,
    bool? reportStop,
  }) {
    if (repair != null) {
      if (!repair.isMapPosition ||
          destination != null ||
          bypass != null ||
          reportStop != null) {
        throw ArgumentError('Repair requires an exclusive valid endpoint.');
      }
      return _workerCommand('buildRoad', expectedRevision, unitId, {
        'repair': {'col': repair.col, 'row': repair.row},
      });
    }
    _checkBypass(destination, bypass, reportStop);
    return _workerCommand('buildRoad', expectedRevision, unitId, {
      if (destination != null) 'destination': destination,
      if (bypass != null) 'bypass': {'col': bypass.col, 'row': bypass.row},
      if (reportStop ?? (bypass != null)) 'reportStop': true,
    });
  }

  static void _checkBypass(
    String? destination,
    AonwCoordinate? bypass,
    bool? reportStop,
  ) {
    if (reportStop == true && bypass == null) {
      throw ArgumentError('Only a bypass can report an interruption.');
    }
    if (bypass != null && (destination == null || destination.trim().isEmpty)) {
      throw ArgumentError.value(
        destination,
        'destination',
        'A bypass needs a supply city.',
      );
    }
    if (bypass != null && !bypass.isMapPosition) {
      throw ArgumentError.value(bypass, 'bypass', 'Invalid construction site.');
    }
  }

  static AonwClientRequest automate({
    required int expectedRevision,
    required String unitId,
  }) => _workerCommand('automateWorker', expectedRevision, unitId);

  static AonwClientRequest _workerCommand(
    String type,
    int expectedRevision,
    String unitId, [
    Map<String, Object?> fields = const {},
  ]) => AonwClientRequest._({
    'type': 'dispatch',
    'command': {
      'type': type,
      'expectedRevision': expectedRevision,
      'unitId': unitId,
      ...fields,
    },
  });
}
