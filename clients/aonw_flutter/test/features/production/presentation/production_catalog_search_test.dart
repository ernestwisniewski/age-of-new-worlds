import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_building_sort.dart';
import 'package:aonw_flutter/features/production/presentation/production_catalog.dart';
import 'package:aonw_flutter/features/production/presentation/production_choice_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'production_banner_fixture.dart';
import 'production_search_fixture.dart';

void main() {
  testWidgets('search exposes collapsed matches and clear restores grouping', (
    tester,
  ) async {
    await tester.pumpWidget(searchApp());
    expect(find.widgetWithText(ProductionChoiceCard, 'Workshop'), findsNothing);
    await _search(tester, 'workshop');
    final workshop = find.widgetWithText(ProductionChoiceCard, 'Workshop');
    expect(workshop, findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.descendant(of: workshop, matching: find.byType(FilledButton)),
          )
          .onPressed,
      isNull,
    );
    await _search(tester, 'no matching result');
    expect(find.byType(ProductionChoiceCard), findsNothing);
    expect(
      find.byKey(const ValueKey('production-no-search-results')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('production-clear-search')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('production-no-search-results')),
      findsNothing,
    );
    expect(
      find.widgetWithText(ProductionChoiceCard, 'Granary'),
      findsOneWidget,
    );
    expect(workshop, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'search survives a query loading phase and clears for another city',
    (tester) async {
      await tester.pumpWidget(searchApp());
      await _search(tester, 'Library');
      await tester.pumpWidget(
        searchApp(state: const ProductionState.loading('preview-city')),
      );
      expect(find.byKey(const ValueKey('production-search')), findsNothing);
      await tester.pumpWidget(searchApp());
      await tester.pumpAndSettle();
      expect(_query(tester), 'Library');
      expect(
        find.widgetWithText(ProductionChoiceCard, 'Great Library'),
        findsOneWidget,
      );
      await tester.pumpWidget(
        searchApp(options: searchOptions(cityId: 'athens')),
      );
      await tester.pumpAndSettle();
      expect(_query(tester), isEmpty);
      expect(
        find.widgetWithText(ProductionChoiceCard, 'Granary'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'sort, sections and viewport survive loading but do not leak between cities',
    (tester) async {
      await tester.pumpWidget(searchApp());
      await tester.tap(find.byKey(const ValueKey('production-building-sort')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sort-science')).last);
      await tester.pumpAndSettle();
      await _expand(tester, 'production-future-buildings');
      await _expand(tester, 'production-completed-buildings');
      final scroll = tester
          .widget<CustomScrollView>(
            find.byKey(const ValueKey('production-catalog-scroll')),
          )
          .controller!;
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final offset = scroll.offset;
      expect(offset, greaterThan(0));
      await tester.pumpWidget(
        searchApp(state: const ProductionState.loading('preview-city')),
      );
      await tester.pumpWidget(searchApp());
      await tester.pumpAndSettle();
      final restored = tester
          .widget<ProductionCatalog>(find.byType(ProductionCatalog))
          .preferences;
      expect(restored.buildingSort, ProductionBuildingSort.science);
      expect(restored.futureOpen, isTrue);
      expect(restored.completedOpen, isTrue);
      expect(restored.scrollOffset, closeTo(offset, 1));
      await tester.pumpWidget(
        searchApp(options: searchOptions(cityId: 'athens')),
      );
      await tester.pumpAndSettle();
      final fresh = tester
          .widget<ProductionCatalog>(find.byType(ProductionCatalog))
          .preferences;
      expect(fresh.buildingSort, ProductionBuildingSort.recommended);
      expect(fresh.futureOpen, isFalse);
      expect(fresh.completedOpen, isFalse);
      expect(fresh.scrollOffset, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('inspection returns to the same filtered catalog', (
    tester,
  ) async {
    await tester.pumpWidget(bannerApp(options: searchOptions(), modal: true));
    await _search(tester, 'granary');
    final row = find.widgetWithText(ProductionChoiceCard, 'Granary');
    await tester.tap(
      find.descendant(of: row, matching: find.byTooltip('Details: Granary')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('production-target-details')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('close-production-details')));
    await tester.pumpAndSettle();
    expect(_query(tester), 'granary');
    expect(row, findsOneWidget);
    expect(find.widgetWithText(ProductionChoiceCard, 'Port'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _search(WidgetTester tester, String value) async {
  await tester.enterText(
    find.byKey(const ValueKey('production-search')),
    value,
  );
  await tester.pumpAndSettle();
}

String _query(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(const ValueKey('production-search')))
    .controller!
    .text;

Future<void> _expand(WidgetTester tester, String name) async {
  final tile = find.byKey(ValueKey((name, 'preview-city')));
  await tester.ensureVisible(tile);
  await tester.tap(find.descendant(of: tile, matching: find.byType(ListTile)));
  await tester.pumpAndSettle();
}
