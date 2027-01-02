part of 'protocol_player_view.dart';

/// Why the engine halted an explicit resupply order, for the owner only.
enum AonwSupplyReturnStop {
  lostSight,
  occupied,
  blockade,
  threatenedRoad,
  enemyRange,
  supplyLost,
  routeUnavailable,
}

enum AonwBypassStopReason {
  lostSight,
  occupied,
  blockade,
  enemyRange,
  anchorLost,
  routeUnavailable,
  displaced,
}

/// Report from the owner's last interrupted road order. The endpoint is the
/// previously approved destination, never the location of an unseen enemy.
final class AonwBypassStop {
  const AonwBypassStop({required this.reason, required this.endpoint});

  factory AonwBypassStop.fromJson(Object? source) {
    final value = readObject(source, 'bypass interruption');
    requireKeys(value, const {'reason', 'endpoint'}, 'bypass interruption');
    final endpoint = AonwCoordinate.fromJson(value['endpoint']);
    if (!endpoint.isMapPosition) {
      throw const FormatException('Invalid bypass endpoint.');
    }
    for (final reason in AonwBypassStopReason.values) {
      if (reason.name == value['reason']) {
        return AonwBypassStop(reason: reason, endpoint: endpoint);
      }
    }
    throw const FormatException('Unknown bypass interruption.');
  }

  final AonwBypassStopReason reason;
  final AonwCoordinate endpoint;
}

final class AonwOwnedUnitDetails {
  const AonwOwnedUnitDetails({
    required this.canOfferCityFounding,
    required this.canExcavateArtifact,
    required this.canStoreArtifact,
    required this.army,
    required this.queuedPath,
    required this.merchantTradeRoute,
    required this.workerJob,
    required this.cityFoundingJob,
    required this.workerAssignment,
    required this.excavatingArtifactId,
    required this.workerBuildCharges,
    required this.experiencePoints,
    this.hasArmySupply = false,
    this.needsArmySupply = false,
    this.supplyReturnStop,
    this.bypassStop,
    this.repairStop,
    this.improvementRepairStop,
  }) : assert(!hasArmySupply || !needsArmySupply);

  factory AonwOwnedUnitDetails.fromJson(Object? source) {
    final value = readObject(source, 'owned unit details');
    _validateDetailKeys(value);
    final (hasSupply, needsSupply) = _supplyFlags(value);
    final armyFlag = hasSupply || needsSupply;
    return AonwOwnedUnitDetails(
      hasArmySupply: hasSupply,
      needsArmySupply: needsSupply,
      supplyReturnStop: _readStop(value, needsSupply),
      bypassStop: _readWorkerStop(value, 'bypassStop', armyFlag),
      repairStop: _readWorkerStop(value, 'repairStop', armyFlag),
      improvementRepairStop: _readWorkerStop(
        value,
        'improvementRepairStop',
        armyFlag,
      ),
      canOfferCityFounding: readBool(
        value['canOfferCityFounding'],
        'canOfferCityFounding',
      ),
      canExcavateArtifact: readBool(
        value['canExcavateArtifact'],
        'canExcavateArtifact',
      ),
      canStoreArtifact: readBool(value['canStoreArtifact'], 'canStoreArtifact'),

      army: readList(
        value['army'],
        'unit army',
        (item, _) => AonwArmyTroop.fromJson(item),
      ),
      queuedPath: value['queuedPath'] == null
          ? null
          : AonwQueuedMovePath.fromJson(value['queuedPath']),
      merchantTradeRoute: value['merchantTradeRoute'] == null
          ? null
          : AonwMerchantTradeRoute.fromJson(value['merchantTradeRoute']),
      workerJob: value['workerJob'] == null
          ? null
          : AonwWorkerJobView.fromJson(value['workerJob']),
      cityFoundingJob: value['cityFoundingJob'] == null
          ? null
          : AonwCityFoundingJobView.fromJson(value['cityFoundingJob']),
      workerAssignment: value['workerAssignment'] == null
          ? null
          : AonwCoordinate.fromJson(value['workerAssignment']),
      excavatingArtifactId: readNullableString(
        value['excavatingArtifactId'],
        'excavating artifact id',
      ),
      workerBuildCharges: readUnsigned(
        value['workerBuildCharges'],
        'worker build charges',
      ),
      experiencePoints: readUnsigned(
        value['experiencePoints'],
        'unit experience points',
      ),
    );
  }

  static void _validateDetailKeys(Map<String, Object?> value) {
    requireKeys(value, {
      ..._ownedUnitDetailFields,
      if (value.containsKey('hasArmySupply')) 'hasArmySupply',
      if (value.containsKey('needsArmySupply')) 'needsArmySupply',
      if (value.containsKey('supplyReturnStop')) 'supplyReturnStop',
      ..._workerStopFields.where(value.containsKey),
    }, 'owned unit details');
  }

  static (bool, bool) _supplyFlags(Map<String, Object?> value) {
    final hasSupply = value.containsKey('hasArmySupply');
    final needsSupply = value.containsKey('needsArmySupply');
    if ((hasSupply && needsSupply) ||
        (hasSupply && value['hasArmySupply'] != true) ||
        (needsSupply && value['needsArmySupply'] != true)) {
      throw const FormatException('Invalid AoNW army supply flag.');
    }
    return (hasSupply, needsSupply);
  }

  static AonwSupplyReturnStop? _readStop(
    Map<String, Object?> value,
    bool needsSupply,
  ) {
    if (!value.containsKey('supplyReturnStop')) return null;
    if (!needsSupply || _hasOrder(value)) {
      throw const FormatException('Inconsistent supply return stop.');
    }
    final reason = value['supplyReturnStop'];
    for (final stop in AonwSupplyReturnStop.values) {
      if (stop.name == reason) return stop;
    }
    throw const FormatException('Unknown supply return stop.');
  }

  static const _workerStopFields = {
    'bypassStop',
    'repairStop',
    'improvementRepairStop',
  };

  static AonwBypassStop? _readWorkerStop(
    Map<String, Object?> value,
    String key,
    bool hasArmyFlag,
  ) {
    if (!value.containsKey(key)) return null;
    if (hasArmyFlag ||
        _hasOrder(value) ||
        _workerStopFields.where(value.containsKey).length != 1) {
      throw const FormatException('Inconsistent worker interruption.');
    }
    final stop = AonwBypassStop.fromJson(value[key]);
    if (key != 'bypassStop' && stop.reason == AonwBypassStopReason.anchorLost) {
      throw const FormatException('A repair has no city anchor.');
    }
    return stop;
  }

  static bool _hasOrder(Map<String, Object?> value) {
    const conflictingOrders = [
      'queuedPath',
      'merchantTradeRoute',
      'workerJob',
      'cityFoundingJob',
      'workerAssignment',
      'excavatingArtifactId',
    ];
    return conflictingOrders.any((key) => value[key] != null);
  }

  final AonwBypassStop? bypassStop;
  final AonwBypassStop? repairStop;
  final AonwBypassStop? improvementRepairStop;
  final AonwSupplyReturnStop? supplyReturnStop;
  final bool hasArmySupply;
  final bool needsArmySupply;
  final bool canOfferCityFounding;
  final bool canExcavateArtifact;
  final bool canStoreArtifact;
  final List<AonwArmyTroop> army;
  final AonwQueuedMovePath? queuedPath;
  final AonwMerchantTradeRoute? merchantTradeRoute;
  final AonwWorkerJobView? workerJob;
  final AonwCityFoundingJobView? cityFoundingJob;
  final AonwCoordinate? workerAssignment;
  final String? excavatingArtifactId;
  final int workerBuildCharges;
  final int experiencePoints;
}

const _ownedUnitDetailFields = {
  'canOfferCityFounding',
  'canExcavateArtifact',
  'canStoreArtifact',
  'army',
  'queuedPath',
  'merchantTradeRoute',
  'workerJob',
  'cityFoundingJob',
  'workerAssignment',
  'excavatingArtifactId',
  'workerBuildCharges',
  'experiencePoints',
};
