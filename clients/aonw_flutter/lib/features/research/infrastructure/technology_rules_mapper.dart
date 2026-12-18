part of 'research_view_mapper.dart';

TechnologyEffectView _effect(AonwTechnologyEffect effect) => switch (effect) {
  AonwResourceProductionEffect(:final resource, :final amount) =>
    ResourceProductionEffectView(
      MapResource.values.byName(resource.name),
      amount,
    ),
  AonwTechnologyBonus(:final kind, :final amount) => TechnologyBonusView(
    TechnologyBonusKind.values.byName(kind.name),
    amount,
  ),
  AonwTechnologyMultiplier(:final kind, :final basisPoints) =>
    TechnologyMultiplierView(
      TechnologyMultiplierKind.values.byName(kind.name),
      basisPoints,
    ),
  AonwArmyCombatStatsBonus(:final attack, :final defense, :final hitPoints) =>
    ArmyCombatStatsBonusView(
      attack: attack,
      defense: defense,
      hitPoints: hitPoints,
    ),
};

TechnologyBoostView _boost(AonwTechnologyBoost boost) =>
    switch (boost.condition) {
      AonwImprovementCountCondition(:final improvement, :final count) =>
        ImprovementCountBoostView(
          boost.discountBasisPoints,
          FieldImprovementKind.values.byName(improvement.name),
          count,
        ),
      AonwResourceControlCondition(:final resources) =>
        ResourceControlBoostView(boost.discountBasisPoints, [
          for (final resource in resources)
            MapResource.values.byName(resource.name),
        ]),
    };
