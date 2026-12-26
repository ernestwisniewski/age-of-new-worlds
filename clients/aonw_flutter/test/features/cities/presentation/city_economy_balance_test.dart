import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_balance.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_copy.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_sources.dart';
import 'package:aonw_flutter/features/cities/read_model/city_economy_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'city_economy_fixture.dart';

void main() {
  testWidgets('compares base and net in one accessible row per yield', (
    tester,
  ) async {
    await tester.pumpWidget(
      economyTestApp(child: CityEconomyBalance(economy: detailedEconomy())),
    );
    for (final (kind, label, base, change, net) in [
      ('food', 'Food', 9, '-4', 5),
      ('production', 'Production', 7, '+1', 8),
      ('gold', 'Gold', 2, '+1', 3),
      ('defense', 'Defense', 2, '0', 2),
    ]) {
      final row = find.byKey(ValueKey('city-balance-$kind'));
      expect(
        tester.getSemantics(row).label,
        '$label, Before adjustments $base, Modifiers $change, Final yield $net',
      );
      final adjustment = find.descendant(of: row, matching: find.text(change));
      expect(tester.widget<Text>(adjustment).style!.color, switch (change) {
        '-4' => AonwMapStyle.dangerText,
        '+1' => AonwColorTokens.successLight,
        _ => AonwColorTokens.textSecondary,
      });
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports real deductions and counts without empty source rows', (
    tester,
  ) async {
    final base = detailedEconomy();
    const empty = YieldValueView(food: 0, production: 0, gold: 0, defense: 0);
    final view = CityEconomyView(
      stamp: base.stamp,
      cityId: base.cityId,
      grossYield: base.grossYield,
      netYield: base.netYield,
      science: base.science,
      growth: base.growth,
      cohesion: base.cohesion,
      project: base.project,
      maxControlledHexes: base.maxControlledHexes,
      sources: [
        ...base.sources,
        const CityEconomySourceView(
          kind: CityEconomySourceKindView.artifact,
          count: 0,
          value: empty,
        ),
        const CityEconomySourceView(
          kind: CityEconomySourceKindView.wonders,
          count: 1,
          value: empty,
        ),
      ],
    );
    await tester.pumpWidget(
      economyTestApp(
        child: SingleChildScrollView(child: CityEconomySources(economy: view)),
      ),
    );
    expect(find.text('Artifacts'), findsNothing);
    expect(find.text('Wonders ×1'), findsOneWidget);
    expect(find.text('No resource change'), findsOneWidget);
    expect(find.text('Food 0'), findsNothing);
    expect(find.text('Gold 0'), findsNothing);
    final debit = tester.widget<Text>(find.text('Food -4'));
    expect(debit.style!.color, AonwMapStyle.dangerText);
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['pl', 'de', 'en', 'fr', 'es', 'nl']) {
    testWidgets('compact $locale at 320px and 200% keeps labels with values', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        economyTestApp(
          locale: locale,
          scale: 2,
          child: CityEconomyPanel(
            economy: detailedEconomy(),
            cityName: 'Riverwatch',
            onClose: () {},
          ),
        ),
      );
      final copy = CityEconomyCopy.of(
        tester.element(find.byType(CityEconomyBalance)),
      );
      final food = find.byKey(const ValueKey('city-balance-food'));
      for (final (key, value) in [
        (CityEconomyText.before, '9'),
        (CityEconomyText.adjustment, '-4'),
        (CityEconomyText.after, '5'),
      ]) {
        final item = find.descendant(
          of: food,
          matching: find.text('${copy.text(key)} $value'),
        );
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        expect(item.hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
