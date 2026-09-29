import 'package:aonw_flutter/features/production/presentation/production_catalog_filter.dart';
import 'package:aonw_flutter/features/production/presentation/production_copy.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'production_search_fixture.dart';

void main() {
  test('name search ignores case, spacing and word order', () {
    expect(productionNameMatches('Great Library', ' LIBRARY  great '), isTrue);
    expect(productionNameMatches('Great Library', 'greatly'), isFalse);
    expect(productionNameMatches('Wielka Biblioteka', 'BIBLIO'), isTrue);
    expect(productionNameMatches('Great Library', '   '), isTrue);
  });

  for (final locale in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('$locale filters all categories by displayed names', (
      tester,
    ) async {
      late ProductionCopy copy;
      late AonwLocalizations l10n;
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(locale),
          home: Builder(
            builder: (context) {
              copy = ProductionCopy.of(context);
              l10n = context.aonwL10n;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      final options = searchOptions();
      ProductionCatalogFilter query(String text) =>
          ProductionCatalogFilter(options, copy, '  ${text.toUpperCase()}  ');
      expect(query(l10n.cityContentName('granary')).buildings, [
        options.buildings.first,
      ]);
      expect(query(l10n.presentationName('warrior')).units, options.units);
      expect(
        query(l10n.cityContentName('research')).projects,
        options.projects,
      );
      expect(
        query(l10n.cityContentName('greatLibrary')).wonders,
        options.wonders,
      );
      expect(
        query(l10n.cityContentName('science')).specializations,
        options.specializations,
      );
      expect(query('not present in the catalog').isEmpty, isTrue);
      final all = query('');
      expect(all.buildings, options.buildings);
      expect(all.units, options.units);
      expect(all.projects, options.projects);
      expect(all.wonders, options.wonders);
      expect(all.specializations, options.specializations);
      if (locale == 'pl') {
        expect(query('granary').isEmpty, isTrue);
        expect(query('greatLibrary').isEmpty, isTrue);
      }
    });
  }
}
