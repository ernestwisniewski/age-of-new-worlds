import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../read_model/city_economy_view.dart';

enum CityEconomyText {
  title,
  sources,
  gross,
  net,
  before,
  adjustment,
  after,
  growth,
  storedFood,
  growthCost,
  populationUpkeep,
  netFood,
  foodAfterBuildings,
  stabilityFoodBonus,
  foodDeposit,
  growthHalted,
  noGrowthEstimate,
  growthStabilityShort,
  growthFoodShort,
  growthStabilityHint,
  growthFoodHint,
  growthEstimateUnavailable,
  estimateHint,
  science,
  base,
  buildings,
  specialization,
  technology,
  capAdjustment,
  artifacts,
  wonders,
  project,
  total,
  cohesion,
  coreCity,
  distance,
  connected,
  disconnected,
  cohesionCost,
  projectProduction,
  projectOutput,
}

enum CityGrowthIssue {
  stability(
    CityEconomyText.growthStabilityShort,
    CityEconomyText.growthStabilityHint,
  ),
  food(CityEconomyText.growthFoodShort, CityEconomyText.growthFoodHint);

  const CityGrowthIssue(this.short, this.hint);
  final CityEconomyText short;
  final CityEconomyText hint;
}

extension CityGrowthForecast on CityGrowthDetailsView {
  CityGrowthIssue? get issue {
    // The engine can still grow the city from stored food even if new
    // deposits have stopped. A missing ETA alone does not imply a shortage.
    if (estimatedTurns != null) return null;
    if (growthHalted) return CityGrowthIssue.stability;
    return foodDeposit <= 0 ? CityGrowthIssue.food : null;
  }
}

final class CityEconomyCopy {
  CityEconomyCopy.of(BuildContext context) : l10n = context.aonwL10n;

  final AonwLocalizations l10n;

  String text(CityEconomyText key) => l10n.cityEconomyText(key.name);
  String source(CityEconomySourceKindView kind) =>
      l10n.cityEconomySource(kind.name);
  String number(int value) =>
      NumberFormat.decimalPattern(l10n.localeName).format(value);
  String signed(int value) => '${value > 0 ? '+' : ''}${number(value)}';

  List<(String, int)> scienceSources(CityScienceDetailsView science) => [
    (text(CityEconomyText.base), science.base),
    (text(CityEconomyText.buildings), science.buildings),
    (text(CityEconomyText.specialization), science.specialization),
    (text(CityEconomyText.technology), science.technology),
    (text(CityEconomyText.capAdjustment), science.capAdjustment),
    (text(CityEconomyText.artifacts), science.artifacts),
    (text(CityEconomyText.wonders), science.wonders),
    (text(CityEconomyText.project), science.project),
  ];

  String growthStatus(CityGrowthDetailsView growth) {
    final turns = growth.estimatedTurns;
    if (turns != null) return l10n.cityEconomyGrowthTurns(turns);
    return text(switch (growth.issue) {
      CityGrowthIssue.stability => CityEconomyText.growthHalted,
      CityGrowthIssue.food => CityEconomyText.noGrowthEstimate,
      null => CityEconomyText.growthEstimateUnavailable,
    });
  }
}
