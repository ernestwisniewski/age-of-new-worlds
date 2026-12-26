import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/presentation/merchant_destination_picker.dart';
import 'package:aonw_flutter/features/logistics/presentation/merchant_destination_row.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import '../../map/presentation/widgets/map_merchant_toolbar_fixture.dart';

final _sort = find.byKey(const ValueKey('merchant-destination-sort'));
final _destinations = find.byType(MerchantDestinationRow);

void main() {
  testWidgets(
    'sorting changes only presentation and sends the chosen city ID',
    (tester) async {
      final selections = <String>[];
      await tester.pumpWidget(_app(onDestination: selections.add));
      final rows = tester.widgetList<MerchantDestinationRow>(_destinations);
      expect(rows.map((row) => row.name), ['Asti', 'Brugge', 'Cadiz']);
      expect(rows.first.cost, '4,5 pkt ruchu');
      expect(rows.first.eta, '5 tur');
      expect(find.textContaining('undisclosed'), findsNothing);

      await _chooseSort(tester, 'Czas podróży');
      expect(_names(tester), ['Brugge', 'Cadiz', 'Asti']);
      await _chooseSort(tester, 'Koszt ruchu');
      expect(_names(tester), ['Cadiz', 'Brugge', 'Asti']);
      expect(selections, isEmpty);
      await tester.tap(_destinations.first);
      expect(selections, ['c']);
      await _chooseSort(tester, 'Nazwa miasta');
      expect(_names(tester), ['Asti', 'Brugge', 'Cadiz']);
      expect(selections, ['c']);
    },
  );

  testWidgets(
    'a different selection restores alphabetical order and its own timing',
    (tester) async {
      final route = <String>[];
      final travel = <String>[];
      await tester.pumpWidget(_app(onDestination: route.add));
      await _chooseSort(tester, 'Czas podróży');
      expect(_names(tester).first, 'Brugge');
      await tester.pumpWidget(
        _app(
          mode: MerchantSelectionMode.travelToCity,
          onDestination: travel.add,
        ),
      );
      expect(_names(tester), ['Asti', 'Cadiz']);
      expect(
        tester.widget<MerchantDestinationRow>(_destinations.first).eta,
        '1 tura',
      );
      await _chooseSort(tester, 'Koszt ruchu');
      await tester.tap(_destinations.first);
      expect(route, isEmpty);
      expect(travel, ['c']);
    },
  );

  testWidgets(
    'only the exact in-flight destination is marked and all orders remain disabled',
    (tester) async {
      const action = AssignMerchantRouteActionView(
        unitId: 'merchant',
        destinationCityId: 'b',
      );
      await tester.pumpWidget(_app(pending: action));
      final rows = tester.widgetList<MerchantDestinationRow>(_destinations);
      expect(rows.singleWhere((row) => row.pending).name, 'Brugge');
      expect(rows.every((row) => row.onPressed == null), isTrue);
      await tester.pumpWidget(
        _app(mode: MerchantSelectionMode.travelToCity, pending: action),
      );
      expect(
        tester
            .widgetList<MerchantDestinationRow>(_destinations)
            .any((row) => row.pending),
        isFalse,
      );
    },
  );

  testWidgets('cancel order tooltip identifies the disclosed destination', (
    tester,
  ) async {
    final fixture = MerchantToolbarFixture(
      cityCount: 1,
      order: MerchantFixtureOrder.route,
      names: ['Kraków'],
    );
    await fixture.pump(tester);
    final button = tester.widget<AonwToolbarButton>(
      find.byKey(const ValueKey(('merchant-mode', 'tradeRoute'))),
    );
    expect(button.tooltip, 'Anuluj szlak handlowy · Kraków');
    expect(fixture.logistics.commands, isEmpty);
  });

  for (final origin in [null, (col: 0, row: 0)]) {
    testWidgets(
      'same-name destinations keep their identity after sorting with origin $origin',
      (tester) async {
        final selected = <String>[];
        await tester.pumpWidget(
          _app(duplicate: true, origin: origin, onDestination: selected.add),
        );
        final l10n = tester.element(_sort).aonwL10n;
        final qualifier = [
          if (origin != null) l10n.locationDirection('southEast'),
          l10n.locationOption(2),
        ].join(' · ');
        final rows = _names(tester);
        expect(rows.toSet(), hasLength(3));
        expect(rows.last, endsWith(qualifier));
        await _chooseSort(tester, l10n.merchantText('sortCost'));
        expect(_names(tester)[1], rows.last);
        await tester.tap(find.text(qualifier));
        expect(selected, ['b']);
      },
    );
  }

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets(
      'duplicate city names keep directions visible at 200% in $language',
      (tester) async {
        final selected = <String>[];
        await tester.pumpWidget(
          _app(
            locale: language,
            duplicate: true,
            onDestination: selected.add,
            width: 280,
            scale: 2,
          ),
        );
        final l10n = tester.element(_sort).aonwL10n;
        final direction = find.text(l10n.locationDirection('southEast'));
        expect(find.textContaining('2, 1'), findsNothing);
        expect(_names(tester).toSet(), hasLength(3));
        await tester.ensureVisible(direction);
        await tester.pumpAndSettle();
        expect(direction.hitTestable(), findsOneWidget);
        await tester.tap(direction);
        expect(selected, ['b']);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

List<String> _names(WidgetTester tester) => tester
    .widgetList<MerchantDestinationRow>(_destinations)
    .map((row) => row.name)
    .toList();

Future<void> _chooseSort(WidgetTester tester, String label) async {
  await tester.tap(_sort);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Widget _app({
  String locale = 'pl',
  MerchantSelectionMode mode = MerchantSelectionMode.tradeRoute,
  UnitLogisticsActionView? pending,
  bool duplicate = false,
  MapHexCoordinate? origin = (col: 1, row: 0),
  double width = 400,
  double scale = 1,
  ValueChanged<String>? onDestination,
}) {
  const longName = 'Konstantynopol przy Bosforze';
  return LocalizedTestApp(
    locale: Locale(locale),
    theme: AonwTheme.dark,
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 600),
          textScaler: TextScaler.linear(scale),
        ),
        child: SizedBox(
          width: width,
          child: SingleChildScrollView(
            child: MerchantDestinationPicker(
              mode: mode,
              origin: origin,
              enabled: true,
              state: UnitLogisticsState(
                unitId: 'merchant',
                options: _options(),
                inFlightAction: pending,
              ),
              cities: [
                testCityView(id: 'a', name: duplicate ? longName : 'Asti'),
                testCityView(
                  id: 'b',
                  name: duplicate ? longName : 'Brugge',
                  center: (col: 2, row: 1),
                ),
                testCityView(id: 'c', name: 'Cadiz', center: (col: 3, row: 1)),
              ],
              onDestination: onDestination ?? (_) => fail('Unexpected order'),
            ),
          ),
        ),
      ),
    ),
  );
}

UnitLogisticsOptionsView _options() => UnitLogisticsOptionsView(
  stamp: testSessionStamp(),
  unitId: 'merchant',
  movementUnitsPerPoint: 2,
  autoExplore: null,
  merchantRouteAvailability: MerchantActionAvailabilityView.available,
  merchantTravelAvailability: MerchantActionAvailabilityView.available,
  merchantRouteDestinations: [
    _destination('c', 5, 2),
    _destination('a', 9, 5),
    _destination('b', 8, 2),
    _destination('undisclosed', 1, 1),
  ],
  merchantTravelDestinations: [
    _destination('c', 3, 4),
    _destination('a', 6, 1),
  ],
  detachments: const [],
);

MerchantDestinationOptionView _destination(
  String cityId,
  int cost,
  int turns,
) => MerchantDestinationOptionView(
  cityId: cityId,
  totalCostUnits: cost,
  estimatedTurns: turns,
);
