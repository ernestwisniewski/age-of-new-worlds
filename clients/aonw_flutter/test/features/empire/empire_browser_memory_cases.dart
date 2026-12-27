part of 'empire_browser_test.dart';

ScrollPosition _overviewPosition(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const ValueKey('empire-overview-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

Future<void> _leavePanel(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}

void _memoryCases() {
  testWidgets(
    'a return restores city search, sort, direction and exact scroll offset',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final memory = EmpireBrowserMemory();
      await tester.pumpWidget(_app(memory: memory));
      await _tap(tester, _cities);
      await _tap(tester, _sort);
      await tester.tap(find.text('Gold').last);
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(const ValueKey('empire-sort-direction')));
      await tester.enterText(_search, ' N ');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      _overviewPosition(tester).jumpTo(110);
      await tester.pumpAndSettle();
      final offset = _overviewPosition(tester).pixels;
      expect(offset, greaterThan(0));
      await _leavePanel(tester);
      await tester.pumpWidget(_app(memory: memory));
      await tester.pumpAndSettle();
      expect(_overviewPosition(tester).pixels, closeTo(offset, 0.1));
      expect(tester.widget<TextField>(_search).controller!.text, ' N ');
      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
      expect(
        find.descendant(of: _sort, matching: find.text('Gold')),
        findsOneWidget,
      );
      final rows = tester.widgetList<EmpireCityRow>(find.byType(EmpireCityRow));
      expect(rows.first.summary.cityId, 'city-2');
      await tester.pumpWidget(_app(memory: EmpireBrowserMemory()));
      await tester.pumpAndSettle();
      expect(_search, findsNothing);
      expect(_overviewPosition(tester).pixels, 0);
      await _tap(tester, _cities);
      expect(tester.widget<TextField>(_search).controller!.text, isEmpty);
    },
  );

  testWidgets(
    'unit status and text survive a return and clear when the status disappears',
    (tester) async {
      final memory = EmpireBrowserMemory();
      final query = find.byKey(const ValueKey('empire-unit-search'));
      await tester.pumpWidget(_app(memory: memory));
      await _tap(tester, _ready);
      await _tap(tester, find.byKey(const ValueKey('empire-unit-status')));
      final ordered = find
          .byKey(const ValueKey(('empire-status', 'ordered')))
          .last;
      await _tap(
        tester,
        find.descendant(of: ordered, matching: find.byType(Text)),
      );
      await tester.enterText(query, 'Aug');
      await tester.pumpAndSettle();
      await _leavePanel(tester);
      await tester.pumpWidget(_app(memory: memory));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(query).controller!.text, 'Aug');
      expect(find.text('Augustus'), findsOneWidget);
      await tester.enterText(query, '');
      await tester.pumpAndSettle();
      expect(find.byType(EmpireUnitRow), findsOneWidget);
      await tester.enterText(query, 'Aug');
      await tester.pumpAndSettle();
      final player = targetFeedbackPlayer(
        _player,
        stamp: testSessionStamp(revision: 1),
      );
      await tester.pumpWidget(
        _app(memory: memory, player: player, view: testEmpireOverview(player)),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(query).controller!.text, isEmpty);
      expect(find.byType(EmpireUnitRow), findsNWidgets(2));
    },
  );

  testWidgets('expanded groups and cities are independent on return', (
    tester,
  ) async {
    final memory = EmpireBrowserMemory();
    final city = find.byKey(const ValueKey(('empire-city', 'city-0')));
    await tester.pumpWidget(_app(memory: memory));
    await _reveal(tester, _group);
    await _tap(tester, _group);
    await _tap(tester, city);
    final label = tester.element(city).aonwL10n.empireShowCityTooltip;
    final offset = _overviewPosition(tester).pixels;
    expect(offset, greaterThan(0));
    await _leavePanel(tester);
    await tester.pumpWidget(_app(memory: memory));
    await tester.pumpAndSettle();
    expect(_overviewPosition(tester).pixels, closeTo(offset, 0.1));
    expect(_unit, findsOneWidget);
    expect(find.text(label), findsOneWidget);
    expect(
      find.descendant(of: city, matching: find.text(label)),
      findsOneWidget,
    );
  });

  testWidgets(
    'a fulfilled city filter falls back to current cities and drops the stale query',
    (tester) async {
      final memory = EmpireBrowserMemory();
      await tester.pumpWidget(_app(memory: memory));
      await _tap(tester, _idle);
      await tester.enterText(_search, 'Łódź');
      await tester.pumpAndSettle();
      await _leavePanel(tester);
      final player = targetFeedbackPlayer(
        _player,
        stamp: testSessionStamp(revision: 1),
      );
      await tester.pumpWidget(
        _app(memory: memory, player: player, view: testEmpireOverview(player)),
      );
      await tester.pumpAndSettle();
      expect(_idle, findsNothing);
      expect(tester.widget<TextField>(_search).controller!.text, isEmpty);
      expect(_overviewPosition(tester).pixels, 0);
      await tester.enterText(_search, 'Łódź');
      await tester.pumpAndSettle();
      final single = targetFeedbackPlayer(
        testMapScene(cities: [_city(0)]).player,
        stamp: testSessionStamp(revision: 2),
      );
      await tester.pumpWidget(
        _app(memory: memory, player: single, view: testEmpireOverview(single)),
      );
      await tester.pumpAndSettle();
      expect(_search, findsNothing);
      expect(
        find.byKey(const ValueKey(('empire-city', 'city-0'))),
        findsOneWidget,
      );
      expect(find.text('Łódź'), findsNothing);
      final empty = testMapScene().player;
      await tester.pumpWidget(
        _app(memory: memory, player: empty, view: testEmpireOverview(empty)),
      );
      await tester.pumpAndSettle();
      expect(_cities, findsNothing);
      expect(find.byKey(const ValueKey('empire-priorities')), findsOneWidget);
    },
  );
}
