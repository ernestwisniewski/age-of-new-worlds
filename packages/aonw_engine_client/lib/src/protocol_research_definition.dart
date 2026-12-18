part of 'protocol_query.dart';

/// Passive effects as defined by the ruleset. Percentages use basis points.
sealed class AonwTechnologyEffect {
  const AonwTechnologyEffect();

  factory AonwTechnologyEffect.fromJson(Object? source) {
    final value = readObject(source, 'technology effect');
    return switch (value['kind']) {
      'strategicResourceProduction' => AonwResourceProductionEffect._read(
        value,
      ),
      'globalGoldMultiplier' ||
      'armyProductionMultiplier' ||
      'armyStrengthMultiplier' => AonwTechnologyMultiplier._read(value),
      'cityDefenseBonus' ||
      'maxControlledHexesBonus' ||
      'cityScienceBonus' => AonwTechnologyBonus._read(value),
      'armyCombatStatsBonus' => AonwArmyCombatStatsBonus._read(value),
      _ => throw const FormatException('Unknown technology effect.'),
    };
  }
}

final class AonwResourceProductionEffect extends AonwTechnologyEffect {
  const AonwResourceProductionEffect(this.resource, this.amount);

  factory AonwResourceProductionEffect._read(Map<String, Object?> value) {
    requireKeys(value, const {
      'kind',
      'resource',
      'amount',
    }, 'resource production');
    return AonwResourceProductionEffect(
      AonwResourceType.fromJson(value['resource']),
      _effectAmount(value['amount']),
    );
  }

  final AonwResourceType resource;
  final int amount;
}

enum AonwTechnologyBonusKind {
  cityDefenseBonus,
  maxControlledHexesBonus,
  cityScienceBonus,
}

final class AonwTechnologyBonus extends AonwTechnologyEffect {
  const AonwTechnologyBonus(this.kind, this.amount);

  factory AonwTechnologyBonus._read(Map<String, Object?> value) {
    requireKeys(value, const {'kind', 'amount'}, 'technology bonus');
    return AonwTechnologyBonus(
      AonwTechnologyBonusKind.values.byName(value['kind']! as String),
      _effectAmount(value['amount']),
    );
  }

  final AonwTechnologyBonusKind kind;
  final int amount;
}

enum AonwTechnologyMultiplierKind {
  globalGoldMultiplier,
  armyProductionMultiplier,
  armyStrengthMultiplier,
}

final class AonwTechnologyMultiplier extends AonwTechnologyEffect {
  const AonwTechnologyMultiplier(this.kind, this.basisPoints);

  factory AonwTechnologyMultiplier._read(Map<String, Object?> value) {
    requireKeys(value, const {'kind', 'basisPoints'}, 'technology multiplier');
    return AonwTechnologyMultiplier(
      AonwTechnologyMultiplierKind.values.byName(value['kind']! as String),
      _researchUnsigned(value['basisPoints'], 'technology multiplier'),
    );
  }

  final AonwTechnologyMultiplierKind kind;
  final int basisPoints;
}

final class AonwArmyCombatStatsBonus extends AonwTechnologyEffect {
  const AonwArmyCombatStatsBonus({
    required this.attack,
    required this.defense,
    required this.hitPoints,
  });

  factory AonwArmyCombatStatsBonus._read(Map<String, Object?> value) {
    requireKeys(value, const {
      'kind',
      'attack',
      'defense',
      'hitPoints',
    }, 'army combat stats');
    return AonwArmyCombatStatsBonus(
      attack: _effectAmount(value['attack']),
      defense: _effectAmount(value['defense']),
      hitPoints: _effectAmount(value['hitPoints']),
    );
  }

  final int attack;
  final int defense;
  final int hitPoints;
}

/// An opportunity and its discount are distinct from the applied discount.
final class AonwTechnologyBoost {
  const AonwTechnologyBoost({
    required this.condition,
    required this.discountBasisPoints,
  });

  factory AonwTechnologyBoost.fromJson(Object? source) {
    final value = readObject(source, 'technology boost');
    requireKeys(value, const {
      'condition',
      'discountBasisPoints',
    }, 'technology boost');
    return AonwTechnologyBoost(
      condition: AonwTechnologyBoostCondition.fromJson(value['condition']),
      discountBasisPoints: _researchDiscount(value['discountBasisPoints']),
    );
  }

  final AonwTechnologyBoostCondition condition;
  final int discountBasisPoints;
}

sealed class AonwTechnologyBoostCondition {
  const AonwTechnologyBoostCondition();

  factory AonwTechnologyBoostCondition.fromJson(Object? source) {
    final value = readObject(source, 'boost condition');
    return switch (value['kind']) {
      'improvementCount' => AonwImprovementCountCondition._read(value),
      'controlsAnyResource' => AonwResourceControlCondition._read(value),
      _ => throw const FormatException('Unknown boost condition.'),
    };
  }
}

final class AonwImprovementCountCondition extends AonwTechnologyBoostCondition {
  const AonwImprovementCountCondition(this.improvement, this.count);

  factory AonwImprovementCountCondition._read(Map<String, Object?> value) {
    requireKeys(value, const {
      'kind',
      'improvement',
      'count',
    }, 'improvement count');
    final count = _researchUnsigned(value['count'], 'improvement count');
    if (count == 0) throw const FormatException('Empty improvement condition.');
    return AonwImprovementCountCondition(
      AonwFieldImprovementKind.fromJson(value['improvement']),
      count,
    );
  }

  final AonwFieldImprovementKind improvement;
  final int count;
}

final class AonwResourceControlCondition extends AonwTechnologyBoostCondition {
  AonwResourceControlCondition(List<AonwResourceType> resources)
    : resources = List.unmodifiable(resources);

  factory AonwResourceControlCondition._read(Map<String, Object?> value) {
    requireKeys(value, const {'kind', 'resources'}, 'resource condition');
    final items = value['resources'];
    if (items is! List ||
        items.isEmpty ||
        items.length > AonwResourceType.values.length) {
      throw const FormatException('Invalid boost resource list.');
    }
    final resources = items.map(AonwResourceType.fromJson).toList();
    if (resources.toSet().length != resources.length) {
      throw const FormatException('Duplicate boost resource.');
    }
    return AonwResourceControlCondition(resources);
  }

  final List<AonwResourceType> resources;
}

int _effectAmount(Object? source) {
  final amount = readInt(source, 'technology effect amount');
  if (amount < -0x80000000 || amount > 0x7fffffff) {
    throw const FormatException('Invalid technology effect amount.');
  }
  return amount;
}

int _researchUnsigned(Object? source, String label) {
  final value = readUnsigned(source, label);
  if (value > 0xffffffff) throw FormatException('Invalid $label.');
  return value;
}

int _researchDiscount(Object? source) {
  final points = readUnsigned(source, 'research boost discount');
  if (points > 10000) throw const FormatException('Invalid research discount.');
  return points;
}
