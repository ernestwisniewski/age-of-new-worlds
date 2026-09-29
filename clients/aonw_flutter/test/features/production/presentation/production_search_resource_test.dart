import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'production_search_fixture.dart';

void main() {
  testWidgets(
    'resource identity survives filtering and loading while legality stays current',
    (tester) async {
      final actions = <ProductionActionView>[];
      await tester.pumpWidget(searchApp(onAction: actions.add));
      await _search(tester, 'warrior');
      await tester.tap(find.byType(DropdownButton<Map<MapResource, int>>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coal 3').last);
      await tester.pumpAndSettle();
      await _search(tester, 'workshop');
      expect(find.byType(DropdownButton<Map<MapResource, int>>), findsNothing);
      await _search(tester, 'warrior');
      expect(_resourceValue(tester), searchCoal);
      await tester.pumpWidget(
        searchApp(
          state: const ProductionState.loading('preview-city'),
          onAction: actions.add,
        ),
      );
      await tester.pumpWidget(
        searchApp(
          options: searchOptions(
            resources: [searchCoal, searchIron],
            affordable: {1},
          ),
          onAction: actions.add,
        ),
      );
      await tester.pumpAndSettle();
      expect(_resourceValue(tester), searchCoal);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Produce'))
            .onPressed,
        isNull,
      );
      expect(find.text('Required resources are missing.'), findsOneWidget);
      expect(actions, isEmpty);
      await tester.pumpWidget(
        searchApp(
          options: searchOptions(resources: [searchCoal, searchIron]),
          onAction: actions.add,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Produce'));
      expect(
        (actions.single as StartUnitProductionActionView).resourceOptionIndex,
        0,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'removed variants are not restored and another city starts fresh',
    (tester) async {
      await tester.pumpWidget(searchApp());
      await _search(tester, 'warrior');
      await tester.tap(find.byType(DropdownButton<Map<MapResource, int>>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coal 3').last);
      await tester.pumpAndSettle();
      await _search(tester, 'workshop');
      await tester.pumpWidget(
        searchApp(options: searchOptions(resources: [searchIron])),
      );
      await tester.pumpWidget(searchApp());
      await _search(tester, 'warrior');
      expect(_resourceValue(tester), searchIron);
      await tester.tap(find.byType(DropdownButton<Map<MapResource, int>>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coal 3').last);
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        searchApp(options: searchOptions(cityId: 'athens')),
      );
      await _search(tester, 'warrior');
      expect(_resourceValue(tester), searchIron);
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('$locale search fits phone with 200 percent text', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(searchApp(locale: locale, scale: 2));
      await _search(tester, 'no matching result');
      expect(
        find.byKey(const ValueKey('production-no-search-results')),
        findsOneWidget,
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('production-clear-search')))
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.byKey(const ValueKey('production-clear-search')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _search(WidgetTester tester, String value) async {
  await tester.enterText(
    find.byKey(const ValueKey('production-search')),
    value,
  );
  await tester.pumpAndSettle();
}

Map<MapResource, int>? _resourceValue(WidgetTester tester) => tester
    .widget<DropdownButton<Map<MapResource, int>>>(
      find.byType(DropdownButton<Map<MapResource, int>>),
    )
    .value;
