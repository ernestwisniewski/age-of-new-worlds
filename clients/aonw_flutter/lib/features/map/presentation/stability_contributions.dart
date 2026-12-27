import '../read_model/player_economy_view.dart';

/// Signed contributions in display order. Each surface chooses which zeros to show.
extension StabilityContributions on PlayerStabilityBreakdownView {
  List<({String labelKey, int amount})> get stabilitySources => [
    (labelKey: 'baseOrder', amount: baseOrder),
    (labelKey: 'buildings', amount: buildingSources),
    (labelKey: 'luxuries', amount: luxurySources),
    (labelKey: 'technologies', amount: technologySources),
    (labelKey: 'artifacts', amount: artifactSources),
    (labelKey: 'wonders', amount: wonderSources),
  ];

  List<({String labelKey, int amount})> get stabilityCosts => [
    (labelKey: 'empireSize', amount: -cityCost),
    (labelKey: 'population', amount: -populationCost),
    (labelKey: 'frontier', amount: -cohesionCost),
    (labelKey: 'conqueredCities', amount: -conqueredCityCost),
    (labelKey: 'warWeariness', amount: -warWearinessCost),
    (labelKey: 'hegemonyPressure', amount: -hegemonyTax),
  ];
}
