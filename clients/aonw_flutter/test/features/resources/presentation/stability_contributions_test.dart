import 'package:aonw_flutter/features/map/presentation/stability_contributions.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_details.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_popup.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'resource_test_fixture.dart';

const _stability = PlayerStabilityBreakdownView(
  baseOrder: 6,
  buildingSources: 5,
  luxurySources: 4,
  technologySources: 3,
  artifactSources: 2,
  wonderSources: 1,
  cityCost: 1,
  populationCost: 2,
  cohesionCost: 3,
  conqueredCityCost: 4,
  warWearinessCost: 5,
  hegemonyTax: 6,
  sourceTotal: 21,
  costTotal: 21,
  relativeStandingAdjustment: -2,
  effectiveNet: -2,
  band: PlayerStabilityBandView.strained,
);

void main() {
  test('each source and cost keeps its label, order and sign', () {
    expect(_stability.stabilitySources, [
      (labelKey: 'baseOrder', amount: 6),
      (labelKey: 'buildings', amount: 5),
      (labelKey: 'luxuries', amount: 4),
      (labelKey: 'technologies', amount: 3),
      (labelKey: 'artifacts', amount: 2),
      (labelKey: 'wonders', amount: 1),
    ]);
    expect(_stability.stabilityCosts, [
      (labelKey: 'empireSize', amount: -1),
      (labelKey: 'population', amount: -2),
      (labelKey: 'frontier', amount: -3),
      (labelKey: 'conqueredCities', amount: -4),
      (labelKey: 'warWeariness', amount: -5),
      (labelKey: 'hegemonyPressure', amount: -6),
    ]);
  });

  test(
    'the popup uses the localized contributions and keeps the adjustment in its summary',
    () async {
      final copy = await AonwLocalizations.delegate.load(const Locale('pl'));
      final sections = resourceSections(
        _player(),
        ResourcePopup.stability,
        copy,
      );
      final [summary, sources, costs] = sections;
      expect(summary.lines.map((line) => line.detail.value), [
        copy.resourceText('strained'),
        '+21',
        '-21',
        '-2',
        '-2',
      ]);
      expect(
        summary.lines[3].detail.label,
        copy.resourceText('relativeStanding'),
      );
      for (final (section, rows) in [
        (sources, _stability.stabilitySources),
        (costs, _stability.stabilityCosts),
      ]) {
        expect(section.lines.map((line) => (line.detail.label, line.amount)), [
          for (final row in rows) (copy.resourceText(row.labelKey), row.amount),
        ]);
      }
      expect(sources.lines.first.detail.value, '+6');
      expect(costs.lines.last.detail.value, '-6');
    },
  );

  test(
    'only the popup omits zero sources, preserving base order and all costs',
    () async {
      final player = resourcePlayerFixture();
      final value = player.economy.forecast.stability;
      for (final rows in [value.stabilitySources, value.stabilityCosts]) {
        expect(rows, hasLength(6));
        expect(rows.map((row) => row.amount), everyElement(0));
      }
      final copy = await AonwLocalizations.delegate.load(const Locale('en'));
      final [summary, sources, costs] = resourceSections(
        player,
        ResourcePopup.stability,
        copy,
      );
      expect(summary.lines, hasLength(4));
      expect(sources.lines.single.detail.label, copy.resourceText('baseOrder'));
      expect(sources.lines.single.detail.value, '0');
      expect(costs.lines, hasLength(6));
      expect(costs.lines.map((line) => line.detail.value), everyElement('0'));
    },
  );
}

PlayerMapView _player() {
  final base = resourcePlayerFixture();
  return PlayerMapView(
    actorPlayerId: base.actorPlayerId,
    stamp: base.stamp,
    turnMode: base.turnMode,
    participants: base.participants,
    fog: base.fog,
    turnView: base.turnView,
    diplomacy: base.diplomacy,
    victory: base.victory,
    research: base.research,
    units: base.units,
    economy: PlayerEconomyView(
      strategicResourceInventory: base.economy.strategicResourceInventory,
      strategicResourceShortages: const [],
      gold: 0,
      warWeariness: 0,
      stabilityNet: _stability.effectiveNet,
      strategicResourceStockpile: const [],
      strategicResourceOutput: const [],
      strategicResourceSources: const [],
      forecast: PlayerEconomyForecastView(
        treasury: 0,
        cityIncome: 0,
        projectIncome: 0,
        grossIncome: 0,
        netPerTurn: 0,
        citySources: const [],
        projectSources: const [],
        upkeep: base.economy.forecast.upkeep,
        stability: _stability,
      ),
    ),
  );
}
