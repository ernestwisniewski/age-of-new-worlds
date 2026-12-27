part of 'empire_commitments_test.dart';

final _filter = find.byKey(const ValueKey(('empire-filter', 'commitments')));
final _priorities = find.byKey(const ValueKey('empire-priorities'));
final _contact = find.byKey(const ValueKey(('empire-contact', 'east')));
final _list = find
    .descendant(
      of: find.byKey(const ValueKey('empire-overview-scroll')),
      matching: find.byType(Scrollable),
    )
    .first;

void _panelCases() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.commander).frame(0),
    ]);
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('commitments fit on a narrow phone at 200% in $locale', (
      tester,
    ) async {
      _resize(tester, const Size(320, 640));
      final contacts = <String>[];
      await _openReport(
        tester,
        _partnerPlayer(),
        locale: locale,
        scale: 2,
        onContact: contacts.add,
      );
      final unit = find.byKey(
        const ValueKey(('empire-unit', 'preview-commander')),
      );
      await tester.scrollUntilVisible(unit, 180, scrollable: _list);
      expect(
        find.descendant(of: unit, matching: find.textContaining('Berlin')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(_contact, 180, scrollable: _list);
      await tester.pumpAndSettle();
      await tester.tap(_contact);
      expect(contacts, ['east']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a promise stays visible after the unit leaves the area', (
    tester,
  ) async {
    await _openReport(tester, _player());
    final l10n = tester.element(_filter).aonwL10n;
    await tester.pumpWidget(_app(_player(units: [])));
    await tester.pumpAndSettle();
    expect(find.text(l10n.empireWithdrawalClear), findsOneWidget);
    expect(find.textContaining(l10n.empirePromiseActive), findsWidgets);
    expect(_priorities, findsNothing);
    expect(_contact, findsNothing);
  });

  for (final reopen in [false, true]) {
    testWidgets(
      'last commitment disappears on ${reopen ? "return" : "refresh"}',
      (tester) async {
        _resize(tester, const Size(360, 540));
        final memory = EmpireBrowserMemory();
        await _openReport(
          tester,
          _partnerPlayer(),
          memory: memory,
          onContact: (_) => fail('Unexpected navigation'),
        );
        await tester.scrollUntilVisible(_contact, 150, scrollable: _list);
        await tester.pumpAndSettle();
        expect(
          tester.state<ScrollableState>(_list).position.pixels,
          greaterThan(0),
        );
        if (reopen) await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(_app(_player(messages: []), memory: memory));
        await tester.pumpAndSettle();
        expect(_filter, findsNothing);
        expect(_priorities, findsOneWidget);
        expect(tester.state<ScrollableState>(_list).position.pixels, 0);
      },
    );
  }
}

PlayerMapView _partnerPlayer() {
  final source = _player(
    treaty: true,
    cities: [
      testCityView(
        id: 'foreign',
        ownerPlayerId: 'east',
        name: 'Berlin',
        center: _center,
        owned: false,
      ),
    ],
  );
  return targetFeedbackPlayer(
    source,
    participants: [
      ...source.participants,
      const MatchParticipantView(
        id: 'east',
        name: 'Aleksandra',
        colorValue: 0xff34639b,
        country: MatchParticipantCountryView.germany,
        kind: MatchParticipantKindView.human,
      ),
    ],
  );
}

void _resize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _openReport(
  WidgetTester tester,
  PlayerMapView player, {
  Locale locale = const Locale('en'),
  double scale = 1,
  EmpireBrowserMemory? memory,
  ValueChanged<String>? onContact,
}) async {
  await tester.pumpWidget(
    _app(
      player,
      locale: locale,
      scale: scale,
      memory: memory,
      onContact: onContact,
    ),
  );
  await tester.ensureVisible(_filter);
  await tester.pumpAndSettle();
  await tester.tap(_filter);
  await tester.pumpAndSettle();
}

Widget _app(
  PlayerMapView player, {
  Locale locale = const Locale('en'),
  double scale = 1,
  EmpireBrowserMemory? memory,
  ValueChanged<String>? onContact,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  locale: locale,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: EmpireOverviewPanel(
          player: player,
          memory: memory,
          state: EmpireOverviewReady(testEmpireOverview(player)),
          onContact: onContact,
          onCity: (_) => fail('Unexpected city selection'),
          onUnit: (_) => fail('Unexpected unit selection'),
          onRetry: () => fail('Unexpected retry'),
          onClose: () => fail('Unexpected close'),
        ),
      ),
    ),
  ),
);
