part of 'research_copy.dart';

extension TechnologyRulesCopy on ResearchCopy {
  String era(PlayerTechnologyEraView value) => switch (value) {
    PlayerTechnologyEraView.foundation => _l10n.technologyEraFoundation,
    PlayerTechnologyEraView.settlement => _l10n.technologyEraSettlement,
    PlayerTechnologyEraView.expansion => _l10n.technologyEraExpansion,
    PlayerTechnologyEraView.specialization => _l10n.technologyEraSpecialization,
    PlayerTechnologyEraView.industry => _l10n.technologyEraIndustry,
    PlayerTechnologyEraView.strategy => _l10n.technologyEraStrategy,
  };

  String get effects => _l10n.technologyDetailsEffects;
  String get boosts => _l10n.technologyDetailsBoosts;

  List<String> effectLines(ResearchOptionView option) => [
    if (option.effects.isEmpty) _l10n.technologyDetailsNoEffects,
    for (final effect in option.effects) _effectLabel(effect),
  ];

  List<String> boostLines(ResearchOptionView option) {
    final applied = option.boostDiscountBasisPoints;
    return [
      if (applied > 0) _l10n.technologyBoostActiveBest,
      if (applied > 0 &&
          !option.boosts.any((item) => item.discountBasisPoints == applied))
        '${text(ResearchText.boost)} · ${discount(applied)}',
      if (applied == 0 && option.boosts.isEmpty)
        _l10n.technologyDetailsNoBoosts,
      for (final boost in option.boosts)
        _l10n.technologyBoostLine(
          _conditionLabel(boost),
          discount(boost.discountBasisPoints),
        ),
    ];
  }

  String _conditionLabel(TechnologyBoostView boost) => switch (boost) {
    ImprovementCountBoostView(count: 1, :final improvement) =>
      _l10n.technologyBoostConditionHasImprovement(
        _l10n.researchImprovementName(improvement.name),
      ),
    ImprovementCountBoostView(:final count, :final improvement) =>
      _l10n.technologyBoostConditionImprovementCount(
        count,
        _l10n.researchImprovementName(improvement.name),
      ),
    ResourceControlBoostView(resources: [final resource]) =>
      _l10n.technologyBoostConditionControlsResource(
        _l10n.technologyResourceName(resource.name),
      ),
    ResourceControlBoostView(:final resources) =>
      _l10n.technologyBoostConditionControlsAnyResource(_resources(resources)),
  };

  String _resources(List<MapResource> resources) {
    final names = [
      for (final item in resources) _l10n.technologyResourceName(item.name),
    ]..sort();
    if (names.length < 2) return names.join();
    return _l10n.commonListOr(
      names.take(names.length - 1).join(', '),
      names.last,
    );
  }

  String _effectLabel(TechnologyEffectView effect) => switch (effect) {
    ResourceProductionEffectView(:final amount, :final resource) =>
      _l10n.technologyEffectStrategicResourceProductionBonus(
        amount,
        _l10n.technologyResourceName(resource.name),
      ),
    TechnologyBonusView(:final kind, :final amount) => _bonus(kind, amount),
    TechnologyMultiplierView(:final kind, :final basisPoints) => _multiplier(
      kind,
      discount(basisPoints),
    ),
    ArmyCombatStatsBonusView() => _army(effect),
  };

  String _bonus(TechnologyBonusKind kind, int amount) => switch (kind) {
    TechnologyBonusKind.cityDefenseBonus =>
      _l10n.technologyEffectCityDefenseBonus(amount),
    TechnologyBonusKind.maxControlledHexesBonus =>
      _l10n.technologyEffectMaxControlledHexesBonus(amount),
    TechnologyBonusKind.cityScienceBonus =>
      _l10n.technologyEffectCityScienceBonus(amount),
  };

  String _multiplier(TechnologyMultiplierKind kind, String percent) =>
      switch (kind) {
        TechnologyMultiplierKind.globalGoldMultiplier =>
          _l10n.technologyEffectGlobalGoldMultiplier(percent),
        TechnologyMultiplierKind.armyProductionMultiplier =>
          _l10n.technologyEffectArmyProductionMultiplier(percent),
        TechnologyMultiplierKind.armyStrengthMultiplier =>
          _l10n.technologyEffectArmyStrengthMultiplier(percent),
      };

  String _army(ArmyCombatStatsBonusView stats) {
    String signed(int value) => value > 0 ? '+$value' : '$value';
    final parts = [
      if (stats.attack != 0)
        _l10n.technologyEffectAttackBonus(signed(stats.attack)),
      if (stats.defense != 0)
        _l10n.technologyEffectDefenseBonus(signed(stats.defense)),
      if (stats.hitPoints != 0) '${signed(stats.hitPoints)} HP',
    ];
    return parts.isEmpty
        ? _l10n.technologyEffectNoArmyStatsBonus
        : _l10n.technologyEffectArmyStatsBonus(parts.join(', '));
  }
}
