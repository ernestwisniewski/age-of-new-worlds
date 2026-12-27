import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_comparison_bar.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_stability.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';
import 'empire_stability_fixture.dart';

final _net = find.byKey(const ValueKey('empire-stability-net'));
final _applied = find.byKey(const ValueKey('empire-stability-applied'));
Finder _hint(String key) =>
    find.byKey(ValueKey(('empire-stability-hint', key)));
Finder _total(String key) =>
    find.byKey(ValueKey(('empire-stability-total', key)));

void main() {
  testWidgets(
    'forecast, territory adjustment and applied yields stay distinct',
    (tester) async {
      final copy = await _show(tester, stabilityPlayer());
      expect(tester.widget<Text>(_net).data, '-5');
      expect(tester.widget<Text>(_total('totalSources')).data, '+16');
      expect(tester.widget<Text>(_total('totalCosts')).data, '-20');
      expect(tester.widget<Text>(_total('relativeStanding')).data, '-1');
      expect(tester.widget<Text>(_applied).data, contains('-2'));
      expect(find.text(copy.resourceText('unrest')), findsOneWidget);
      expect(find.text(copy.empireStabilityEffect('unrest')), findsOneWidget);
      expect(find.text(copy.empireStabilityHint('war')), findsOneWidget);
      expect(_hint('peace'), findsNothing);
      expect(_hint('empireSize'), findsOneWidget);
      expect(_hint('luxuries'), findsOneWidget);
      expect(_hint('relativeStanding'), findsNothing);
    },
  );

  testWidgets(
    'all factors use a common scale with stable ties, highest costs first',
    (tester) async {
      final copy = await _show(tester, stabilityPlayer());
      final bars = tester.widgetList<EmpireComparisonBar>(
        find.byType(EmpireComparisonBar),
      );
      expect(bars.map((bar) => bar.label), [
        for (final name in [
          'empireSize',
          'warWeariness',
          'population',
          'conqueredCities',
          'frontier',
          'hegemonyPressure',
          'baseOrder',
          'buildings',
          'luxuries',
          'technologies',
          'wonders',
          'artifacts',
        ])
          copy.resourceText(name),
      ]);
      expect(bars.map((bar) => bar.value), [
        '-6',
        '-5',
        '-3',
        '-3',
        '-2',
        '-1',
        '+6',
        '+3',
        '+2',
        '+2',
        '+2',
        '+1',
      ]);
      expect(bars.first.ratio, 1);
      expect(bars.last.ratio, closeTo(1 / 6, 0.0001));
      expect(bars.elementAt(7).ratio, 0.5);
    },
  );

  testWidgets(
    'war fatigue can outlast combat without a redundant truce suggestion',
    (tester) async {
      final copy = await _show(
        tester,
        stabilityPlayer(atWar: false, applied: -5),
      );
      expect(find.text(copy.empireStabilityHint('peace')), findsOneWidget);
      expect(_hint('war'), findsNothing);
      expect(_applied, findsNothing);
    },
  );

  testWidgets(
    'a zero balance before founding has no phantom costs or warnings',
    (tester) async {
      final copy = await _show(tester, testMapScene().player);
      expect(find.text(copy.empireStabilityEffect('stable')), findsOneWidget);
      expect(_applied, findsNothing);
      expect(_total('relativeStanding'), findsNothing);
      for (final hint in [
        'war',
        'peace',
        'relativeStanding',
        'empireSize',
        'buildings',
      ]) {
        expect(_hint(hint), findsNothing);
      }
      final bars = tester.widgetList<EmpireComparisonBar>(
        find.byType(EmpireComparisonBar),
      );
      expect(bars, hasLength(12));
      expect(bars.every((bar) => bar.value == '0' && bar.ratio == 0), isTrue);
      expect(find.byKey(const ValueKey('empire-stability-idle')), findsNothing);
    },
  );

  testWidgets('a frontier cost can lead even when war weariness is zero', (
    tester,
  ) async {
    final copy = await _show(tester, stabilityPlayer(stability: _frontier));
    expect(find.text(copy.empireStabilityEffect('strained')), findsOneWidget);
    expect(_hint('frontier'), findsOneWidget);
    expect(_hint('research'), findsOneWidget);
    expect(_hint('war'), findsNothing);
    expect(_hint('peace'), findsNothing);
    expect(tester.widget<Text>(_total('relativeStanding')).data, '+1');
    final bars = tester.widgetList<EmpireComparisonBar>(
      find.byType(EmpireComparisonBar),
    );
    expect(bars.first.ratio, 1);
    expect(bars.elementAt(6).ratio, 0.75);
  });

  testWidgets(
    'territory pressure is explained separately from the six cost rows',
    (tester) async {
      final copy = await _show(
        tester,
        stabilityPlayer(stability: _standing, applied: 4),
      );
      expect(tester.widget<Text>(_net).data, '+4');
      expect(find.text(copy.empireStabilityEffect('content')), findsOneWidget);
      expect(_hint('relativeStanding'), findsOneWidget);
      expect(_hint('buildings'), findsOneWidget);
      expect(_applied, findsNothing);
      expect(tester.widget<Text>(_total('totalCosts')).data, '0');
    },
  );
}

Future<AonwLocalizations> _show(
  WidgetTester tester,
  PlayerMapView player,
) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      theme: AonwTheme.dark,
      home: Scaffold(
        body: SingleChildScrollView(
          child: EmpireStability(player: player, onIdleCities: null),
        ),
      ),
    ),
  );
  return tester.element(_net).aonwL10n;
}

const _frontier = PlayerStabilityBreakdownView(
  baseOrder: 6,
  buildingSources: 1,
  luxurySources: 1,
  technologySources: 0,
  artifactSources: 0,
  wonderSources: 0,
  cityCost: 2,
  populationCost: 0,
  cohesionCost: 8,
  conqueredCityCost: 0,
  warWearinessCost: 0,
  hegemonyTax: 0,
  sourceTotal: 8,
  costTotal: 10,
  relativeStandingAdjustment: 1,
  effectiveNet: -1,
  band: PlayerStabilityBandView.strained,
);

const _standing = PlayerStabilityBreakdownView(
  baseOrder: 6,
  buildingSources: 0,
  luxurySources: 0,
  technologySources: 0,
  artifactSources: 0,
  wonderSources: 0,
  cityCost: 0,
  populationCost: 0,
  cohesionCost: 0,
  conqueredCityCost: 0,
  warWearinessCost: 0,
  hegemonyTax: 0,
  sourceTotal: 6,
  costTotal: 0,
  relativeStandingAdjustment: -2,
  effectiveNet: 4,
  band: PlayerStabilityBandView.content,
);
