// Checked against RulesetDefinition::standard by aonw_content/tests/city_health.rs.
const _cityBaseHitPoints = <String, int>{
  'c8bec5b750ded25f60e989dd0e87c6a1a1a7ab87914d574aea830856441ad7ed': 16,
};

/// Returns the public base health before city-specific bonuses, or null when
/// this SDK has no verified entry for the session's exact ruleset hash.
int? cityBaseHitPointsForRuleset(String rulesetHash) =>
    _cityBaseHitPoints[rulesetHash];
