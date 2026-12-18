part of 'research_view.dart';

sealed class TechnologyEffectView {
  const TechnologyEffectView();
}

final class ResourceProductionEffectView extends TechnologyEffectView {
  const ResourceProductionEffectView(this.resource, this.amount);
  final MapResource resource;
  final int amount;
}

enum TechnologyBonusKind {
  cityDefenseBonus,
  maxControlledHexesBonus,
  cityScienceBonus,
}

final class TechnologyBonusView extends TechnologyEffectView {
  const TechnologyBonusView(this.kind, this.amount);
  final TechnologyBonusKind kind;
  final int amount;
}

enum TechnologyMultiplierKind {
  globalGoldMultiplier,
  armyProductionMultiplier,
  armyStrengthMultiplier,
}

final class TechnologyMultiplierView extends TechnologyEffectView {
  const TechnologyMultiplierView(this.kind, this.basisPoints);
  final TechnologyMultiplierKind kind;
  final int basisPoints;
}

final class ArmyCombatStatsBonusView extends TechnologyEffectView {
  const ArmyCombatStatsBonusView({
    required this.attack,
    required this.defense,
    required this.hitPoints,
  });
  final int attack;
  final int defense;
  final int hitPoints;
}

sealed class TechnologyBoostView {
  const TechnologyBoostView(this.discountBasisPoints);
  final int discountBasisPoints;
}

final class ImprovementCountBoostView extends TechnologyBoostView {
  const ImprovementCountBoostView(
    super.discountBasisPoints,
    this.improvement,
    this.count,
  );
  final FieldImprovementKind improvement;
  final int count;
}

final class ResourceControlBoostView extends TechnologyBoostView {
  ResourceControlBoostView(
    super.discountBasisPoints,
    List<MapResource> resources,
  ) : resources = List.unmodifiable(resources);
  final List<MapResource> resources;
}
