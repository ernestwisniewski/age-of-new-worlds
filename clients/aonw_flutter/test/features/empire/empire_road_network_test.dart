import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_road_network.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';

const _block = (col: 2, row: 1);
const _damage = (col: 4, row: 0);

void main() {
  for (final (lang, width, scale) in [
    ('en', 860.0, 1.0),
    ('pl', 320.0, 2.0),
    ('de', 320.0, 2.0),
  ]) {
    testWidgets('road totals and blockade shortcuts at $width in $lang', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final cities = <String>[];
      final workers = <String>[];
      final stopped = lang == 'pl';
      final hexes = <MapHexCoordinate>[];
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(lang),
          theme: AonwTheme.dark,
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: EmpireRoadNetwork(
                  player: _network(stopped).player,
                  onUnit: workers.add,
                  onCity: cities.add,
                  onRoad: hexes.add,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tile = find.byKey(const ValueKey('empire-road-network'));
      final l10n = tester.element(tile).aonwL10n;
      expect(find.text('${l10n.empireRoadNetwork} · 2/3'), findsOneWidget);
      expect(find.text(l10n.empireRoadBenefit(5, 3)), findsOneWidget);
      expect(find.text(l10n.empireRoadBlockades(1)), findsOneWidget);
      expect(find.text(l10n.roadDamageCount(1)), findsOneWidget);
      expect(find.text('Roma'), findsNothing);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text('Roma'), findsOneWidget);
      expect(find.text('Foreign'), findsNothing);
      expect(find.text(l10n.empireRoadIsolated), findsOneWidget);
      expect(find.text(l10n.empireRoadBenefit(3, 1)), findsOneWidget);
      expect(find.text(l10n.roadDamageHint), findsOneWidget);
      expect(find.text(l10n.roadDamageFocus(3, 0)), findsNothing);
      final damage = find.byKey(
        const ValueKey(('empire-road-damage', _damage)),
      );
      await tester.ensureVisible(damage);
      await tester.pumpAndSettle();
      expect(tester.getSize(damage).height, greaterThanOrEqualTo(48));
      await tester.tap(damage);
      expect(hexes, [_damage]);
      final crew = find.byKey(
        const ValueKey(('empire-repair-worker', _damage)),
      );
      expect(
        find.textContaining(
          stopped ? l10n.roadRepairStopped : l10n.roadRepairActive,
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(crew);
      await tester.pumpAndSettle();
      await tester.tap(crew);
      expect(workers, ['crew']);
      expect(hexes, [_damage]);
      final blockade = find.byKey(
        const ValueKey(('empire-road-blockade', _block)),
      );
      await tester.ensureVisible(blockade);
      await tester.pumpAndSettle();
      expect(tester.getSize(blockade).height, greaterThanOrEqualTo(48));
      await tester.tap(blockade);
      expect(hexes, [_damage, _block]);
      expect(cities, isEmpty);
      final city = find.byKey(const ValueKey(('empire-road-city', 'city-b')));
      await tester.ensureVisible(city);
      await tester.pumpAndSettle();
      await tester.tap(city);
      expect(cities, ['city-b']);
      expect(tester.takeException(), isNull);
    });
  }
}

MapScene _network(bool stopped) => testMapScene(
  units: [
    testVisibleUnit(
      id: 'crew',
      kind: VisibleUnitKind.worker,
      coordinate: _damage,
      workerJob: stopped
          ? null
          : const RoadConstructionJobView(
              target: _damage,
              remainingTurns: 1,
              totalTurns: 3,
              repair: true,
              path: [_damage],
            ),
      repairStop: stopped
          ? const BypassStopView(
              endpoint: _damage,
              reason: BypassStopReasonView.enemyRange,
            )
          : null,
    ),
  ],
  cols: 6,
  cities: [
    testCityView(
      id: 'city-a',
      name: 'Roma',
      roadConnection: (gold: 2, supply: 2),
    ),
    testCityView(
      id: 'city-b',
      name: 'Nowe Miasto nad Pilicą i Dolina Słońca',
      center: (col: 3, row: 1),
      roadConnection: (gold: 3, supply: 1),
    ),
    testCityView(id: 'city-c', center: (col: 4, row: 1)),
    testCityView(
      id: 'foreign',
      name: 'Foreign',
      ownerPlayerId: 'other',
      owned: false,
      center: (col: 5, row: 1),
    ),
  ],
  roads: const [
    RoadView(
      coordinate: _damage,
      condition: TransportConditionView.pillaged,
      ownedDamage: true,
    ),
    RoadView(
      coordinate: (col: 3, row: 0),
      condition: TransportConditionView.pillaged,
    ),
    RoadView(
      coordinate: _block,
      condition: TransportConditionView.operational,
      network: RoadNetworkStatusView.blockaded,
    ),
    RoadView(
      coordinate: (col: 2, row: 0),
      condition: TransportConditionView.operational,
      network: RoadNetworkStatusView.connected,
    ),
    RoadView(
      coordinate: (col: 5, row: 0),
      condition: TransportConditionView.operational,
    ),
  ],
);
