part of 'protocol_query.dart';

final class AonwWorkerOptionsResult extends AonwQueryResult {
  AonwWorkerOptionsResult({
    required this.stamp,
    required this.unitId,
    required this.coordinate,
    required List<AonwWorkerImprovementOption> improvements,
    required List<AonwWorkerBlockedImprovement> blockedImprovements,
    required this.canAssign,
    required this.canBuildRoad,
    required this.roadBuildTurns,
    required this.roadRejectionCode,
    List<AonwRoadPlan> roadPlans = const [],
    List<AonwRoadRepairPlan> repairPlans = const [],
    List<AonwImprovementRepairPlan> improvementRepairPlans = const [],
    this.bypassReview,
    required this.automation,
  }) : improvementRepairPlans = List.unmodifiable(improvementRepairPlans),
       repairPlans = List.unmodifiable(repairPlans),
       roadPlans = List.unmodifiable(roadPlans),
       improvements = List.unmodifiable(improvements),
       blockedImprovements = List.unmodifiable(blockedImprovements);

  factory AonwWorkerOptionsResult.fromJson(Map<String, Object?> value) {
    _workerKeys(value);
    final canBuild = readBool(value['canBuildRoad'], 'worker road option');
    final turns = value['roadBuildTurns'] == null
        ? null
        : readUnsigned(value['roadBuildTurns'], 'road build turns');
    final blocker = _roadRejection(value['roadRejectionCode']);
    if (canBuild != (turns != null) ||
        (turns != null &&
            (turns == 0 || turns > 0xffffffff || blocker != null))) {
      throw const FormatException('Inconsistent road construction option.');
    }
    final coordinate = AonwCoordinate.fromJson(value['coordinate']);
    final (plans, review) = _workerRoads(value, coordinate);
    return AonwWorkerOptionsResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      unitId: readString(value['unitId'], 'worker options unit id'),
      coordinate: coordinate,
      repairPlans: _repairPlans(
        value,
        coordinate,
        'repairPlans',
        AonwRoadRepairPlan.fromJson,
      ),
      improvementRepairPlans: _repairPlans(
        value,
        coordinate,
        'improvementRepairPlans',
        AonwImprovementRepairPlan.fromJson,
      ),
      roadPlans: plans,
      bypassReview: review,
      improvements: readList(
        value['improvements'],
        'worker improvement options',
        (item, _) => AonwWorkerImprovementOption.fromJson(item),
      ),
      blockedImprovements: readList(
        value['blockedImprovements'],
        'blocked worker improvements',
        (item, _) => AonwWorkerBlockedImprovement.fromGroup(item),
      ).expand((group) => group).toList(growable: false),
      canAssign: readBool(value['canAssign'], 'worker assignment option'),
      canBuildRoad: canBuild,
      roadBuildTurns: turns,
      roadRejectionCode: blocker,
      automation: value['automation'] == null
          ? null
          : AonwWorkerAutomationOption.fromJson(value['automation']),
    );
  }

  final AonwSessionStamp stamp;
  final String unitId;
  final AonwCoordinate coordinate;
  final List<AonwWorkerImprovementOption> improvements;
  final List<AonwWorkerBlockedImprovement> blockedImprovements;
  final bool canAssign;
  final bool canBuildRoad;
  final List<AonwRoadPlan> roadPlans;
  final List<AonwRoadRepairPlan> repairPlans;
  final List<AonwImprovementRepairPlan> improvementRepairPlans;
  final AonwBypassReview? bypassReview;
  final int? roadBuildTurns;
  final AonwCommandRejectionCode? roadRejectionCode;
  final AonwWorkerAutomationOption? automation;
}

void _workerKeys(Map<String, Object?> value) {
  requireKeys(value, {
    if (value.containsKey('repairPlans')) 'repairPlans',
    if (value.containsKey('improvementRepairPlans')) 'improvementRepairPlans',
    if (value.containsKey('roadPlans')) 'roadPlans',
    if (value.containsKey('bypassReview')) 'bypassReview',
    'type',
    'stamp',
    'unitId',
    'coordinate',
    'improvements',
    'blockedImprovements',
    'canAssign',
    'canBuildRoad',
    'roadBuildTurns',
    'roadRejectionCode',
    'automation',
  }, 'worker options');
}

AonwCommandRejectionCode? _roadRejection(Object? raw) {
  if (raw == null) return null;
  final code = AonwCommandRejectionCode.fromWire(
    readString(raw, 'road construction blocker'),
  );
  const reasons = {
    AonwCommandRejectionCode.workerRoadUnavailable,
    AonwCommandRejectionCode.roadConstructionExistingRoad,
    AonwCommandRejectionCode.roadConstructionCity,
    AonwCommandRejectionCode.roadConstructionEnemyTerritory,
    AonwCommandRejectionCode.roadConstructionImpassableTerrain,
  };
  if (!reasons.contains(code)) {
    throw const FormatException('Unrelated road construction blocker.');
  }
  return code;
}

final class AonwWorkerImprovementOption {
  const AonwWorkerImprovementOption({
    required this.improvement,
    required this.buildTurns,
    required this.yieldDelta,
    required this.recommended,
  });

  factory AonwWorkerImprovementOption.fromJson(Object? source) {
    final value = readObject(source, 'worker improvement option');
    requireKeys(value, const {
      'improvement',
      'buildTurns',
      'yieldDelta',
      'recommended',
    }, 'worker improvement option');
    return AonwWorkerImprovementOption(
      improvement: AonwFieldImprovementKind.fromJson(value['improvement']),
      buildTurns: readUnsigned(value['buildTurns'], 'worker build turns'),
      yieldDelta: AonwYieldValue.fromJson(value['yieldDelta']),
      recommended: readBool(value['recommended'], 'worker recommendation'),
    );
  }

  final AonwFieldImprovementKind improvement;
  final int buildTurns;
  final AonwYieldValue yieldDelta;
  final bool recommended;
}

enum AonwWorkerImprovementBlock {
  unavailable,
  notControlled,
  cityCenter,
  alreadyImproved,
  requiresResearch,
  requiresTerrain,
  requiresRiver,
  requiresResource,
}

final class AonwWorkerBlockedImprovement {
  const AonwWorkerBlockedImprovement({
    required this.improvement,
    required this.reason,
  });

  static List<AonwWorkerBlockedImprovement> fromGroup(Object? source) {
    final value = readObject(source, 'blocked worker improvement group');
    requireKeys(value, const {
      'improvements',
      'reason',
    }, 'blocked worker improvement group');
    final name = readString(value['reason'], 'worker improvement block');
    final reason = AonwWorkerImprovementBlock.values.firstWhere(
      (entry) => entry.name == name,
      orElse: () =>
          throw const FormatException('Unknown worker improvement block.'),
    );
    final group = readList(
      value['improvements'],
      'blocked improvement kinds',
      (kind, _) => AonwWorkerBlockedImprovement(
        improvement: AonwFieldImprovementKind.fromJson(kind),
        reason: reason,
      ),
    );
    if (group.isEmpty)
      throw const FormatException('Empty blocked improvement group.');
    return group;
  }

  final AonwFieldImprovementKind improvement;
  final AonwWorkerImprovementBlock reason;
}
