part of 'empire_economy_test.dart';

Finder _priority(String id) => find.byKey(ValueKey(('empire-priority', id)));
Finder _filter(String id) => find.byKey(ValueKey(('empire-filter', id)));
final _toggle = find.byKey(const ValueKey('empire-toggle-priorities'));
final _priorities = find.byKey(const ValueKey('empire-priorities'));

void _priorityCases() {
  for (final (name, size) in [
    ('phone', const Size(366, 692)),
    ('desktop', const Size(860, 738)),
  ]) {
    testWidgets('empire golden priorities $name', (tester) async {
      _resize(tester, size);
      await tester.pumpWidget(_app(_player(crisis: true), locale: 'pl'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('empire-economy-golden')),
        matchesGoldenFile('goldens/empire_priorities_$name.png'),
      );
    });
  }

  testWidgets('Tab enters the newly expanded priorities in reading order', (
    tester,
  ) async {
    _resize(tester, const Size(390, 844));
    await tester.pumpWidget(_app(_player(crisis: true)));
    await tester.pumpAndSettle();
    FocusNode focus(Finder tile) => Focus.of(
      tester.element(
        find.descendant(of: tile, matching: find.byType(Text)).first,
      ),
    );
    focus(_toggle).requestFocus();
    await tester.pumpAndSettle();
    final position = tester.getTopLeft(_toggle);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(_toggle), position);
    expect(focus(_toggle).hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focus(_priority('noOutput')).hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(tester.widget<EmpireCityRow>(_cards).summary.cityId, 'order');
  });

  testWidgets(
    'prioritizes threats and current decisions and keeps review filters exact',
    (tester) async {
      _resize(tester, const Size(390, 844));
      final cities = <String>[];
      await tester.pumpWidget(_app(_player(crisis: true), onCity: cities.add));
      await tester.pumpAndSettle();
      final order = [
        for (final key in ['exposure', 'treasury', 'stability', 'idleCities'])
          tester.getTopLeft(_priority(key)).dy,
      ];
      expect(order, orderedEquals([...order]..sort()));
      expect(_priority('noOutput'), findsNothing);
      expect(_toggle.hitTestable(), findsOneWidget);
      await _tapPriority(tester, _toggle);
      for (final key in ['noOutput', 'shortages', 'readyUnits', 'noFood']) {
        expect(_priority(key), findsOneWidget);
      }
      await _tapPriority(tester, _priority('noOutput'));
      expect(_priorities, findsNothing);
      expect(_cards, findsOneWidget);
      expect(tester.widget<EmpireCityRow>(_cards).summary.cityId, 'order');
      await _tapPriority(tester, _filter('noOutput'));
      expect(_priority('shortages'), findsOneWidget);
      await _tapPriority(tester, _priority('shortages'));
      expect(find.byKey(const ValueKey('empire-gold-net')), findsOneWidget);
      await _tapPriority(tester, _economy);
      await _tapPriority(tester, _priority('stability'));
      expect(
        find.byKey(const ValueKey('empire-stability-net')),
        findsOneWidget,
      );
      await _tapPriority(tester, _filter('stability'));
      await _tapPriority(tester, _priority('treasury'));
      _expectGold(tester, 'net', '-7');
      await _tapPriority(tester, _economy);
      await _tapPriority(tester, _toggle);
      expect(_priority('noOutput'), findsNothing);
      expect(cities, isEmpty);
    },
  );

  testWidgets('enemy range only shows the affected city and unit', (
    tester,
  ) async {
    final cities = <String>[];
    await tester.pumpWidget(_app(_player(crisis: true), onCity: cities.add));
    await tester.pumpAndSettle();
    await _tapPriority(tester, _priority('exposure'));
    expect(_cards, findsOneWidget);
    expect(tester.widget<EmpireCityRow>(_cards).summary.cityId, 'order');
    final unit = find.byType(EmpireUnitRow);
    expect(tester.widget<EmpireUnitRow>(unit).summary.unitId, 'warrior-1');
    expect(find.textContaining('Enemy'), findsNothing);
    expect(cities, isEmpty);
    await _tapPriority(
      tester,
      find.byKey(const ValueKey(('empire-city', 'order'))),
    );
    expect(cities, ['order']);
    await _tapPriority(tester, _filter('exposure'));
    expect(_priorities, findsOneWidget);
  });

  testWidgets(
    'replaces resolved alerts and distinguishes a negative treasury from a forecast',
    (tester) async {
      await tester.pumpWidget(_app(_player(crisis: true)));
      await tester.pumpAndSettle();
      final l10n = tester.element(_priorities).aonwL10n;
      expect(find.text(l10n.empireTreasuryRisk), findsOneWidget);
      await tester.pumpWidget(_app(_player(treasury: -1, cost: 10)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.empireTreasuryNegative), findsOneWidget);
      expect(_priority('exposure'), findsNothing);
      expect(_priority('stability'), findsNothing);
      await tester.pumpWidget(_app(_player(treasury: 21), healthy: true));
      await tester.pumpAndSettle();
      expect(_priority('treasury'), findsNothing);
      expect(_priority('idleCities'), findsNothing);
      expect(_priority('noOutput'), findsNothing);
      expect(_priority('noFood'), findsNothing);
      expect(_priority('shortages'), findsOneWidget);
      await tester.pumpWidget(_app(testMapScene().player, healthy: true));
      await tester.pumpAndSettle();
      expect(find.text(l10n.empireNoPriorities), findsOneWidget);
      expect(_toggle, findsNothing);
      expect(_priority('shortages'), findsNothing);
      expect(_priority('readyUnits'), findsNothing);
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets(
      'all priorities are reachable with 200% text at 320px in $locale',
      (tester) async {
        _resize(tester, const Size(320, 680));
        await tester.pumpWidget(
          _app(_player(crisis: true), locale: locale.languageCode, scale: 2),
        );
        await tester.pumpAndSettle();
        await _tapPriority(tester, _toggle);
        await _tapPriority(tester, _priority('noFood'));
        expect(_cards, findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _tapPriority(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
  await tester.pumpAndSettle();
}
