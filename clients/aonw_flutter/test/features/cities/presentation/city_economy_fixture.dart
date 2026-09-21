import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/read_model/city_economy_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter/material.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

CityEconomyView detailedEconomy({
  String cityId = 'preview-city',
  CityGrowthDetailsView? growth,
  CityEconomyProjectView? project = const CityEconomyProjectView(
    kind: 'research',
    production: 8,
    output: 4,
  ),
}) => CityEconomyView(
  stamp: testSessionStamp(),
  cityId: cityId,
  sources: const [
    CityEconomySourceView(
      kind: CityEconomySourceKindView.center,
      count: 1,
      value: YieldValueView(food: 2, production: 1, gold: 1, defense: 0),
    ),
    CityEconomySourceView(
      kind: CityEconomySourceKindView.population,
      count: 2,
      value: YieldValueView(food: 6, production: 2, gold: 0, defense: 0),
    ),
    CityEconomySourceView(
      kind: CityEconomySourceKindView.buildings,
      count: 0,
      value: YieldValueView(food: 1, production: 4, gold: 1, defense: 2),
    ),
    CityEconomySourceView(
      kind: CityEconomySourceKindView.stability,
      count: 0,
      value: YieldValueView(food: 0, production: 1, gold: 1, defense: 0),
    ),
    CityEconomySourceView(
      kind: CityEconomySourceKindView.populationUpkeep,
      count: 0,
      value: YieldValueView(food: -4, production: 0, gold: 0, defense: 0),
    ),
  ],
  grossYield: const YieldValueView(food: 9, production: 7, gold: 2, defense: 2),
  netYield: const YieldValueView(food: 5, production: 8, gold: 3, defense: 2),
  growth:
      growth ??
      const CityGrowthDetailsView(
        storedFood: 3,
        growthCost: 19,
        populationUpkeep: 4,
        netFood: 5,
        foodAfterBuildings: 7,
        stabilityFoodBonus: 1,
        foodDeposit: 8,
        growthHalted: false,
        estimatedTurns: 2,
      ),
  science: const CityScienceDetailsView(
    base: 2,
    buildings: 3,
    specialization: 1,
    technology: 2,
    capAdjustment: -3,
    artifacts: 2,
    wonders: 1,
    project: 4,
    total: 12,
  ),
  cohesion: const CityCohesionDetailsView(
    coreCityId: 'core-city',
    distance: 6,
    connected: false,
    cost: 3,
  ),
  maxControlledHexes: 8,
  project: project,
);

Widget economySelection({
  required CityEconomyView economy,
  bool hasInspection = true,
  bool enabled = true,
  VoidCallback? onCommand,
}) {
  final base = testCityInspectionView(cityId: economy.cityId);
  return CityPanel(
    state: CityState(
      cityId: economy.cityId,
      inspection: hasInspection
          ? CityInspectionView(
              economy: economy,
              cityYield: base.cityYield,
              workedHexes: base.workedHexes,
              expansion: base.expansion,
            )
          : null,
    ),
    enabled: enabled,
    city: testCityView(id: economy.cityId, name: 'Riverwatch'),
    coreCityName: 'Firstwatch',
    onToggleFoundingHex: (_) => onCommand?.call(),
    onConfirmFounding: () => onCommand?.call(),
    onCancelFounding: () => onCommand?.call(),
    onStartManagement: (_) => onCommand?.call(),
    onCancelManagement: () => onCommand?.call(),
  );
}

Widget economyTestApp({
  required Widget child,
  String locale = 'en',
  double scale = 1,
}) => LocalizedTestApp(
  locale: Locale(locale),
  theme: AonwTheme.dark,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: Center(
          child: RepaintBoundary(
            key: const ValueKey('city-economy-golden'),
            child: AonwHudSurface(
              maxWidth: 840,
              padding: const EdgeInsets.all(12),
              child: child,
            ),
          ),
        ),
      ),
    ),
  ),
);
