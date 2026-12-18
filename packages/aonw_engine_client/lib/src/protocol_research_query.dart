part of 'protocol_query.dart';

enum AonwTechnologyAvailability {
  unlocked,
  active,
  available,
  lockedByPrerequisites,
  lockedByTechnology;

  factory AonwTechnologyAvailability.fromJson(Object? source) {
    final wire = readString(source, 'technology availability');
    return values.firstWhere(
      (value) => value.name == wire,
      orElse: () =>
          throw FormatException('Unknown AoNW technology availability $wire.'),
    );
  }
}

sealed class AonwTechnologyUnlock {
  const AonwTechnologyUnlock();

  factory AonwTechnologyUnlock.fromJson(Object? source) {
    final value = readObject(source, 'technology unlock');
    return switch (value['kind']) {
      'building' => AonwTechnologyBuildingUnlock.fromJson(value),
      'improvement' => AonwTechnologyImprovementUnlock.fromJson(value),
      'resourceVisibility' => AonwTechnologyResourceVisibilityUnlock.fromJson(
        value,
      ),
      'unit' => AonwTechnologyUnitUnlock.fromJson(value),
      'wonder' => AonwTechnologyWonderUnlock.fromJson(value),
      final Object? kind => throw FormatException(
        'Unknown AoNW technology unlock $kind.',
      ),
    };
  }
}

final class AonwTechnologyBuildingUnlock extends AonwTechnologyUnlock {
  const AonwTechnologyBuildingUnlock(this.building);

  factory AonwTechnologyBuildingUnlock.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {'kind', 'buildingType'}, 'building unlock');
    return AonwTechnologyBuildingUnlock(
      AonwCityBuildingType.fromJson(value['buildingType']),
    );
  }

  final AonwCityBuildingType building;
}

final class AonwTechnologyImprovementUnlock extends AonwTechnologyUnlock {
  const AonwTechnologyImprovementUnlock(this.improvement);

  factory AonwTechnologyImprovementUnlock.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {'kind', 'improvement'}, 'improvement unlock');
    return AonwTechnologyImprovementUnlock(
      AonwFieldImprovementKind.fromJson(value['improvement']),
    );
  }

  final AonwFieldImprovementKind improvement;
}

final class AonwTechnologyResourceVisibilityUnlock
    extends AonwTechnologyUnlock {
  const AonwTechnologyResourceVisibilityUnlock(this.resource);

  factory AonwTechnologyResourceVisibilityUnlock.fromJson(
    Map<String, Object?> value,
  ) {
    requireKeys(value, const {
      'kind',
      'resource',
    }, 'resource visibility unlock');
    return AonwTechnologyResourceVisibilityUnlock(
      AonwResourceType.fromJson(value['resource']),
    );
  }

  final AonwResourceType resource;
}

final class AonwTechnologyUnitUnlock extends AonwTechnologyUnlock {
  const AonwTechnologyUnitUnlock(this.unit);

  factory AonwTechnologyUnitUnlock.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {'kind', 'unitType'}, 'unit unlock');
    return AonwTechnologyUnitUnlock(AonwUnitKind.fromJson(value['unitType']));
  }

  final AonwUnitKind unit;
}

final class AonwTechnologyWonderUnlock extends AonwTechnologyUnlock {
  const AonwTechnologyWonderUnlock(this.wonder);

  factory AonwTechnologyWonderUnlock.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {'kind', 'wonderType'}, 'wonder unlock');
    return AonwTechnologyWonderUnlock(
      AonwWonderType.fromJson(value['wonderType']),
    );
  }

  final AonwWonderType wonder;
}

final class AonwResearchOption {
  AonwResearchOption({
    required this.technology,
    required this.availability,
    required this.era,
    required List<AonwTechnologyEffect> effects,
    required List<AonwTechnologyBoost> boosts,
    required this.effectiveCost,
    required this.progress,
    required this.boostDiscountBasisPoints,
    required List<AonwTechnologyId> prerequisites,
    required List<AonwTechnologyId> blockedBy,
    required List<AonwTechnologyUnlock> unlocks,
    this.turnsRemaining,
  }) : effects = List.unmodifiable(effects),
       boosts = List.unmodifiable(boosts),
       prerequisites = List.unmodifiable(prerequisites),
       blockedBy = List.unmodifiable(blockedBy),
       unlocks = List.unmodifiable(unlocks);

  factory AonwResearchOption.fromJson(Object? source) {
    final value = readObject(source, 'research option');
    requireKeys(value, const {
      'technologyId',
      'availability',
      'era',
      'effects',
      'boosts',
      'effectiveCost',
      'progress',
      'boostDiscountBasisPoints',
      'prerequisites',
      'blockedBy',
      'unlocks',
      'turnsRemaining',
    }, 'research option');
    return AonwResearchOption(
      technology: AonwTechnologyId.fromJson(value['technologyId']),
      era: AonwTechnologyEra.fromJson(value['era']),
      effects: readList(
        value['effects'],
        'technology effects',
        (item, _) => AonwTechnologyEffect.fromJson(item),
      ),
      boosts: readList(
        value['boosts'],
        'technology boosts',
        (item, _) => AonwTechnologyBoost.fromJson(item),
      ),
      availability: AonwTechnologyAvailability.fromJson(value['availability']),
      effectiveCost: readUnsigned(
        value['effectiveCost'],
        'effective research cost',
      ),
      progress: readInt(value['progress'], 'research progress'),
      turnsRemaining: _researchOptionTurns(value['turnsRemaining']),
      boostDiscountBasisPoints: _researchDiscount(
        value['boostDiscountBasisPoints'],
      ),
      prerequisites: readList(
        value['prerequisites'],
        'research prerequisites',
        (item, _) => AonwTechnologyId.fromJson(item),
      ),
      blockedBy: readList(
        value['blockedBy'],
        'research blockers',
        (item, _) => AonwTechnologyId.fromJson(item),
      ),
      unlocks: readList(
        value['unlocks'],
        'research unlocks',
        (item, _) => AonwTechnologyUnlock.fromJson(item),
      ),
    );
  }

  final AonwTechnologyId technology;
  final AonwTechnologyAvailability availability;
  final AonwTechnologyEra era;
  final List<AonwTechnologyEffect> effects;
  final List<AonwTechnologyBoost> boosts;
  final int effectiveCost;
  final int progress;
  final int? turnsRemaining;
  final int boostDiscountBasisPoints;
  final List<AonwTechnologyId> prerequisites;
  final List<AonwTechnologyId> blockedBy;
  final List<AonwTechnologyUnlock> unlocks;
}

int? _researchOptionTurns(Object? value) {
  if (value == null) return null;
  final turns = readInt(value, 'research turn estimate');
  if (turns <= 0 || turns > 0xffffffff) {
    throw const FormatException('Invalid research option turn estimate.');
  }
  return turns;
}

final class AonwResearchOptionsResult extends AonwQueryResult {
  AonwResearchOptionsResult({
    required this.stamp,
    required this.playerId,
    required this.activeTechnology,
    required this.scienceOverflow,
    required this.scienceYield,
    required List<AonwResearchOption> options,
    List<AonwResearchRecommendation> recommendations = const [],
  }) : recommendations = List.unmodifiable(recommendations),
       options = List.unmodifiable(options);

  factory AonwResearchOptionsResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'playerId',
      'activeTechnologyId',
      'scienceOverflow',
      'scienceYield',
      'options',
      'recommendations',
    }, 'research options');
    final catalog = value['options'];
    if (catalog is List && catalog.length > AonwTechnologyId.values.length) {
      throw const FormatException('Too many research options.');
    }
    return AonwResearchOptionsResult(
      recommendations: _researchRecommendations(value['recommendations']),
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      playerId: readString(value['playerId'], 'research player id'),
      activeTechnology: value['activeTechnologyId'] == null
          ? null
          : AonwTechnologyId.fromJson(value['activeTechnologyId']),
      scienceOverflow: readInt(value['scienceOverflow'], 'science overflow'),
      scienceYield: AonwScienceYieldBreakdown.fromJson(value['scienceYield']),
      options: readList(
        catalog,
        'research options',
        (item, _) => AonwResearchOption.fromJson(item),
      ),
    );
  }

  final AonwSessionStamp stamp;
  final String playerId;
  final AonwTechnologyId? activeTechnology;
  final int scienceOverflow;
  final AonwScienceYieldBreakdown scienceYield;
  final List<AonwResearchOption> options;
  final List<AonwResearchRecommendation> recommendations;
}
