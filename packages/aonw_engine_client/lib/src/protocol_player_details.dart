part of 'protocol_player_view.dart';

enum AonwPlayerTurnState {
  active,
  finished;

  factory AonwPlayerTurnState.fromJson(Object? source) {
    final name = readString(source, 'player turn state');
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw FormatException('Unknown AoNW turn state $name.'),
    );
  }
}

final class AonwPlayerTurnLifecycle {
  const AonwPlayerTurnLifecycle({
    required this.canEndTurn,
    required this.ownState,
    required this.ownSubmitted,
    required this.requiredSubmissionCount,
    required this.submittedCount,
  });

  factory AonwPlayerTurnLifecycle.fromJson(Object? source) {
    final value = readObject(source, 'player turn lifecycle');
    requireKeys(value, const {
      'canEndTurn',
      'ownState',
      'ownSubmitted',
      'requiredSubmissionCount',
      'submittedCount',
    }, 'player turn lifecycle');
    return AonwPlayerTurnLifecycle(
      canEndTurn: readBool(value['canEndTurn'], 'end turn availability'),
      ownState: value['ownState'] == null
          ? null
          : AonwPlayerTurnState.fromJson(value['ownState']),
      ownSubmitted: readBool(value['ownSubmitted'], 'own submitted state'),
      requiredSubmissionCount: readUnsigned(
        value['requiredSubmissionCount'],
        'required submission count',
      ),
      submittedCount: readUnsigned(value['submittedCount'], 'submitted count'),
    );
  }

  /// Lifecycle eligibility independent of the recipient's pending selection.
  final bool canEndTurn;
  final AonwPlayerTurnState? ownState;
  final bool ownSubmitted;
  final int requiredSubmissionCount;
  final int submittedCount;
}

enum AonwTransportCondition {
  operational,
  pillaged;

  factory AonwTransportCondition.fromJson(Object? source) {
    final name = readString(source, 'transport condition');
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () =>
          throw FormatException('Unknown AoNW transport condition $name.'),
    );
  }
}

final class AonwFieldImprovementView {
  const AonwFieldImprovementView({
    required this.coordinate,
    required this.improvement,
    required this.ownedByRecipient,
    this.pillaged = false,
  });

  factory AonwFieldImprovementView.fromJson(Object? source) {
    final value = readObject(source, 'field improvement view');
    final kind = AonwFieldImprovementKind.fromJson(value['improvement']);
    requireKeys(value, {
      'coordinate',
      'improvement',
      'ownedByRecipient',
      if (value['pillaged'] == true && kind.supportsPillage) 'pillaged',
    }, 'field improvement view');
    return AonwFieldImprovementView(
      coordinate: AonwCoordinate.fromJson(value['coordinate']),
      improvement: kind,
      pillaged: value['pillaged'] == true,
      ownedByRecipient: readBool(
        value['ownedByRecipient'],
        'field improvement ownership',
      ),
    );
  }

  final AonwCoordinate coordinate;
  final AonwFieldImprovementKind improvement;
  final bool ownedByRecipient;
  final bool pillaged;
}

enum AonwRoadNetworkStatus {
  connected,
  blockaded,
  isolated;

  factory AonwRoadNetworkStatus.fromJson(Object? source) {
    final name = readString(source, 'road network status');
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () =>
          throw FormatException('Unknown AoNW road network status $name.'),
    );
  }
}

final class AonwRoadView {
  const AonwRoadView({
    required this.coordinate,
    required this.condition,
    this.network,
    this.ownedDamage = false,
  });

  factory AonwRoadView.fromJson(Object? source) {
    final value = readObject(source, 'road view');
    requireKeys(value, {
      'coordinate',
      'condition',
      if (value.containsKey('network')) 'network',
      if (value.containsKey('ownedDamage')) 'ownedDamage',
    }, 'road view');
    final condition = AonwTransportCondition.fromJson(value['condition']);
    final ownedDamage = value.containsKey('ownedDamage');
    if (ownedDamage &&
        (value['ownedDamage'] != true ||
            condition != AonwTransportCondition.pillaged)) {
      throw const FormatException('Invalid owned road damage.');
    }
    final network = _optional(value['network'], AonwRoadNetworkStatus.fromJson);
    if (network != null && condition != AonwTransportCondition.operational) {
      throw const FormatException(
        'Pillaged road cannot carry a network status.',
      );
    }
    return AonwRoadView(
      coordinate: AonwCoordinate.fromJson(value['coordinate']),
      condition: condition,
      network: network,
      ownedDamage: ownedDamage,
    );
  }

  final AonwCoordinate coordinate;
  final AonwTransportCondition condition;
  final AonwRoadNetworkStatus? network;
  final bool ownedDamage;
}

sealed class AonwWorkerJobView {
  const AonwWorkerJobView({
    required this.target,
    required this.remainingTurns,
    required this.totalTurns,
  });

  factory AonwWorkerJobView.fromJson(Object? source) {
    final value = readObject(source, 'worker job view');
    return switch (value['type']) {
      'fieldImprovement' => AonwFieldImprovementJobView.fromJson(value),
      'roadRepair' || 'improvementRepair' => _repairJob(value),
      'roadConstruction' => AonwRoadConstructionJobView.fromJson(value),
      final Object? type => throw FormatException('Unknown worker job $type.'),
    };
  }

  final AonwCoordinate target;
  final int remainingTurns;
  final int totalTurns;
}

final class AonwFieldImprovementJobView extends AonwWorkerJobView {
  const AonwFieldImprovementJobView({
    required super.target,
    required this.improvement,
    required super.remainingTurns,
    required super.totalTurns,
  });

  factory AonwFieldImprovementJobView.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'target',
      'improvement',
      'remainingTurns',
      'totalTurns',
    }, 'field improvement worker job');
    return AonwFieldImprovementJobView(
      target: AonwCoordinate.fromJson(value['target']),
      improvement: AonwFieldImprovementKind.fromJson(value['improvement']),
      remainingTurns: readUnsigned(value['remainingTurns'], 'remaining turns'),
      totalTurns: readUnsigned(value['totalTurns'], 'total turns'),
    );
  }

  final AonwFieldImprovementKind improvement;
}

final class AonwRoadConstructionJobView extends AonwWorkerJobView {
  const AonwRoadConstructionJobView({
    required super.target,
    required super.remainingTurns,
    required super.totalTurns,
    this.destination,
    bool repair = false,
    this.repairedImprovement,
    this.bypass,
    this.path = const [],
  }) : repair = repair || repairedImprovement != null;

  final String? destination;
  final bool repair;
  final AonwFieldImprovementKind? repairedImprovement;
  final AonwCoordinate? bypass;
  final List<AonwCoordinate> path;

  factory AonwRoadConstructionJobView.fromJson(Map<String, Object?> value) {
    final planned = value.containsKey('destination');
    requireKeys(value, {
      if (planned) ...['destination', 'path'],
      if (value.containsKey('bypass')) 'bypass',
      'type',
      'target',
      'remainingTurns',
      'totalTurns',
    }, 'road construction worker job');
    final target = AonwCoordinate.fromJson(value['target']);
    final destination = planned
        ? readString(value['destination'], 'road destination')
        : null;
    final path = planned
        ? readList(
            value['path'],
            'remaining road',
            (item, _) => AonwCoordinate.fromJson(item),
          )
        : const <AonwCoordinate>[];
    if (destination != null &&
        (destination.trim().isEmpty ||
            path.isEmpty ||
            path.first.col != target.col ||
            path.first.row != target.row)) {
      throw const FormatException('Inconsistent remaining road path.');
    }
    return AonwRoadConstructionJobView(
      target: target,
      bypass: _remainingBypass(value, path),
      destination: destination,
      path: path,
      remainingTurns: readUnsigned(value['remainingTurns'], 'remaining turns'),
      totalTurns: readUnsigned(value['totalTurns'], 'total turns'),
    );
  }
}

AonwCoordinate? _remainingBypass(
  Map<String, Object?> value,
  List<AonwCoordinate> path,
) {
  if (!value.containsKey('bypass')) return null;
  final bypass = AonwCoordinate.fromJson(value['bypass']);
  if (!bypass.isMapPosition ||
      path.isEmpty ||
      bypass.col != path.last.col ||
      bypass.row != path.last.row) {
    throw const FormatException('Inconsistent remaining bypass endpoint.');
  }
  return bypass;
}

enum AonwTroopKind {
  warrior,
  archer,
  settler;

  factory AonwTroopKind.fromJson(Object? source) {
    final wire = readString(source, 'troop kind');
    return values.firstWhere(
      (kind) => kind.name == wire,
      orElse: () => throw FormatException('Unknown AoNW troop kind $wire.'),
    );
  }
}

final class AonwArmyTroop {
  const AonwArmyTroop({required this.kind, required this.count});

  factory AonwArmyTroop.fromJson(Object? source) {
    final value = readObject(source, 'army troop');
    requireKeys(value, const {'kind', 'count'}, 'army troop');
    return AonwArmyTroop(
      kind: AonwTroopKind.fromJson(value['kind']),
      count: readUnsigned(value['count'], 'troop count'),
    );
  }

  final AonwTroopKind kind;
  final int count;
}

final class AonwPersistedMovementStep {
  const AonwPersistedMovementStep({
    required this.coordinate,
    required this.enterCostUnits,
    required this.cumulativeCostUnits,
  });

  factory AonwPersistedMovementStep.fromJson(Object? source) {
    final value = readObject(source, 'persisted movement step');
    requireKeys(value, const {
      'col',
      'row',
      'enterCostUnits',
      'cumulativeCostUnits',
    }, 'persisted movement step');
    return AonwPersistedMovementStep(
      coordinate: AonwCoordinate(
        col: readInt(value['col'], 'movement step column'),
        row: readInt(value['row'], 'movement step row'),
      ),
      enterCostUnits: readUnsigned(value['enterCostUnits'], 'step entry cost'),
      cumulativeCostUnits: readUnsigned(
        value['cumulativeCostUnits'],
        'step cumulative cost',
      ),
    );
  }

  final AonwCoordinate coordinate;
  final int enterCostUnits;
  final int cumulativeCostUnits;
}

final class AonwQueuedMovePath {
  const AonwQueuedMovePath({
    required this.target,
    required this.steps,
    required this.stepTurns,
    required this.roadStepIndices,
    this.supplyRecovery = false,
  });

  factory AonwQueuedMovePath.fromJson(Object? source) {
    final value = readObject(source, 'queued movement path');
    final guarded = value.containsKey('supplyRecovery');
    requireKeys(value, {
      if (guarded) 'supplyRecovery',
      'targetCol',
      'targetRow',
      'steps',
      'stepTurns',
      'roadStepIndices',
    }, 'queued movement path');
    if (guarded && value['supplyRecovery'] != true) {
      throw const FormatException('Invalid queued supply recovery flag.');
    }
    return AonwQueuedMovePath(
      supplyRecovery: guarded,
      target: AonwCoordinate(
        col: readInt(value['targetCol'], 'queued target column'),
        row: readInt(value['targetRow'], 'queued target row'),
      ),
      stepTurns: readList(
        value['stepTurns'],
        'route step turns',
        (item, _) => readUnsigned(item, 'route step turn'),
      ),
      roadStepIndices: readList(
        value['roadStepIndices'],
        'road step indices',
        (item, _) => readUnsigned(item, 'road step index'),
      ),
      steps: readList(
        value['steps'],
        'queued movement steps',
        (item, _) => AonwPersistedMovementStep.fromJson(item),
      ),
    );
  }

  final AonwCoordinate target;
  final bool supplyRecovery;
  final List<AonwPersistedMovementStep> steps;
  final List<int> stepTurns;
  final List<int> roadStepIndices;
}

final class AonwMerchantTradeRoute {
  const AonwMerchantTradeRoute({
    required this.originCityId,
    required this.destinationCityId,
    required this.steps,
    required this.transportNetworkFingerprint,
    required this.stepTurns,
    required this.roadStepIndices,
  });

  factory AonwMerchantTradeRoute.fromJson(Object? source) {
    final value = readObject(source, 'merchant trade route');
    requireKeys(value, const {
      'originCityId',
      'destinationCityId',
      'steps',
      'transportNetworkFingerprint',
      'stepTurns',
      'roadStepIndices',
    }, 'merchant trade route');
    return AonwMerchantTradeRoute(
      originCityId: readString(value['originCityId'], 'route origin city'),
      destinationCityId: readString(
        value['destinationCityId'],
        'route destination city',
      ),
      stepTurns: readList(
        value['stepTurns'],
        'route step turns',
        (item, _) => readUnsigned(item, 'route step turn'),
      ),
      roadStepIndices: readList(
        value['roadStepIndices'],
        'road step indices',
        (item, _) => readUnsigned(item, 'road step index'),
      ),
      steps: readList(
        value['steps'],
        'merchant route steps',
        (item, _) => AonwPersistedMovementStep.fromJson(item),
      ),
      transportNetworkFingerprint: readString(
        value['transportNetworkFingerprint'],
        'transport network fingerprint',
      ),
    );
  }

  final String originCityId;
  final String destinationCityId;
  final List<AonwPersistedMovementStep> steps;
  final List<int> stepTurns;
  final List<int> roadStepIndices;
  final String transportNetworkFingerprint;
}

final class AonwCityFoundingJobView {
  const AonwCityFoundingJobView({
    required this.center,
    required this.controlledHexes,
    required this.remainingTurns,
    required this.totalTurns,
  });

  factory AonwCityFoundingJobView.fromJson(Object? source) {
    final value = readObject(source, 'city founding job');
    requireKeys(value, const {
      'center',
      'controlledHexes',
      'remainingTurns',
      'totalTurns',
    }, 'city founding job');
    return AonwCityFoundingJobView(
      center: AonwCoordinate.fromJson(value['center']),
      controlledHexes: readList(
        value['controlledHexes'],
        'city founding controlled hexes',
        (item, _) => AonwCoordinate.fromJson(item),
      ),
      remainingTurns: readUnsigned(value['remainingTurns'], 'remaining turns'),
      totalTurns: readUnsigned(value['totalTurns'], 'total turns'),
    );
  }

  final AonwCoordinate center;
  final List<AonwCoordinate> controlledHexes;
  final int remainingTurns;
  final int totalTurns;
}
