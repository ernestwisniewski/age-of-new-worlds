import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/application/resource_trade_offers_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/resource_trade_editor.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'diplomacy_fixture.dart';

void main() {
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  testWidgets('purchase preview follows input and preserves terms at 200%', (
    tester,
  ) async {
    _size(tester, const Size(390, 844));
    final actions = <DiplomacyActionView>[];
    final amount = find.byKey(const ValueKey('diplomacy-amount'));
    final duration = find.byKey(const ValueKey('diplomacy-duration'));
    await tester.pumpWidget(_app(onAction: actions.add));
    expect(tester.getTopLeft(amount).dy, tester.getTopLeft(duration).dy);
    expect(find.text('-1 gold/turn'), findsOneWidget);
    expect(find.text('Maximum payment: 19 gold per turn'), findsOneWidget);

    await tester.enterText(amount, '19');
    await tester.enterText(duration, '8');
    await tester.pump();
    expect(find.text('-19 gold/turn'), findsOneWidget);
    await tester.pumpWidget(_app(scale: 2, onAction: actions.add));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(duration).dy,
      greaterThan(tester.getBottomLeft(amount).dy),
    );
    expect(tester.widget<TextField>(amount).controller!.text, '19');
    expect(tester.widget<TextField>(duration).controller!.text, '8');

    await tester.enterText(amount, '');
    await tester.pump();
    expect(find.text('-19 gold/turn'), findsNothing);
    expect(find.text('Maximum payment: 19 gold per turn'), findsOneWidget);
    await tester.enterText(amount, '0');
    await tester.pump();
    expect(find.text('0 gold/turn'), findsOneWidget);
    expect(actions, isEmpty);
  });

  testWidgets(
    'purchase sends engine choice with exact input and rejects excessive payment',
    (tester) async {
      final actions = <DiplomacyActionView>[];
      await tester.pumpWidget(_app(onAction: actions.add));
      await tester.enterText(
        find.byKey(const ValueKey('diplomacy-amount')),
        '20',
      );
      await tester.tap(find.byKey(const ValueKey('submit-diplomacy-action')));
      await tester.pump();
      expect(actions, isEmpty);
      expect(
        find.byKey(const ValueKey('diplomacy-form-error')),
        findsOneWidget,
      );
      final dropdown = find.byType(DropdownButtonFormField<MapResource>);
      expect(
        tester
            .widget<DropdownButton<MapResource>>(
              find.byType(DropdownButton<MapResource>),
            )
            .items!
            .map((v) => v.value),
        [MapResource.iron, MapResource.marble],
      );
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marble').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('diplomacy-amount')),
        '0',
      );
      await tester.enterText(
        find.byKey(const ValueKey('diplomacy-duration')),
        '9',
      );
      await tester.tap(find.byKey(const ValueKey('submit-diplomacy-action')));
      final action = actions.single as OpenResourceTradeActionView;
      expect(
        (
          action.targetPlayerId,
          action.resource,
          action.goldPerTurn,
          action.durationTurns,
        ),
        ('player-2', MapResource.marble, 0, 9),
      );
    },
  );

  testWidgets('a missing requested import requires an explicit new choice', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    final warning = find.byKey(const ValueKey('trade-purchase-unavailable'));
    await tester.pumpWidget(
      _app(initialPurchase: MapResource.oil, onAction: actions.add),
    );
    expect(warning, findsOneWidget);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await tester.tap(find.byType(DropdownButtonFormField<MapResource>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marble').last);
    await tester.pumpAndSettle();
    expect(warning, findsNothing);
    expect(actions, isEmpty);
    await tester.tap(submit);
    expect(
      (actions.single as OpenResourceTradeActionView).resource,
      MapResource.marble,
    );
  });

  testWidgets('an offer refresh invalidates the previous submit callback', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(
      _app(initialPurchase: MapResource.iron, onAction: actions.add),
    );
    final submit = tester
        .widget<FilledButton>(find.byType(FilledButton))
        .onPressed!;
    await tester.pumpWidget(
      _app(
        initialPurchase: MapResource.iron,
        onAction: actions.add,
        state: testResourceTradeOffers(empty: true),
      ),
    );
    expect(
      find.byKey(const ValueKey('trade-purchase-unavailable')),
      findsOneWidget,
    );
    submit();
    expect(actions, isEmpty);
  });

  testWidgets('exchange sends the offered pair and viewers cannot submit', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(exchange: true, onAction: actions.add));
    expect(find.byKey(const ValueKey('diplomacy-amount')), findsNothing);
    expect(find.byKey(const ValueKey('trade-payment-preview')), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('diplomacy-duration')),
      '12',
    );
    await tester.tap(find.byKey(const ValueKey('submit-diplomacy-action')));
    final action = actions.single as OpenResourceExchangeActionView;
    expect(
      (action.offeredResource, action.requestedResource, action.durationTurns),
      (MapResource.iron, MapResource.marble, 12),
    );
    await tester.pumpWidget(_app(exchange: true, enabled: false));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.enabled, isFalse);
    }
  });

  testWidgets(
    'war, empty, stale contact and loading cannot send; failures retry exact contact',
    (tester) async {
      final retries = <String>[];
      for (final state in [
        testResourceTradeOffers(blockedByWar: true),
        testResourceTradeOffers(empty: true),
        const ResourceTradeOffersState(counterpartPlayerId: 'other'),
        const ResourceTradeOffersState(
          counterpartPlayerId: 'player-2',
          loading: true,
        ),
      ]) {
        await tester.pumpWidget(_app(state: state));
        expect(find.byType(FilledButton), findsNothing);
        expect(find.byType(TextField), findsNothing);
      }
      await tester.pumpWidget(
        _app(
          state: const ResourceTradeOffersState(
            counterpartPlayerId: 'player-2',
            failure: DiplomacyFailureView(DiplomacyFailureCode.requestFailed),
          ),
          onRetry: retries.add,
        ),
      );
      await tester.tap(find.text('Try again'));
      expect(retries, ['player-2']);
    },
  );

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final exchange in [false, true]) {
      testWidgets('$language trade exchange=$exchange at 200%', (tester) async {
        _size(tester, const Size(390, 844));
        await tester.pumpWidget(
          _app(locale: language, scale: 2, exchange: exchange),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byWidgetPredicate((widget) => widget is DropdownButtonFormField),
        );
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(
          find.byKey(const ValueKey('submit-diplomacy-action')),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final sample in [
    ('phone', const Size(390, 844), 'pl', false),
    ('tablet', const Size(1024, 768), 'de', true),
    ('desktop', const Size(1440, 900), 'en', false),
  ]) {
    testWidgets('trade offers golden ${sample.$1}', (tester) async {
      _size(tester, sample.$2);
      await tester.pumpWidget(_app(locale: sample.$3, exchange: sample.$4));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('trade-golden')),
        matchesGoldenFile('goldens/trade_offers_${sample.$1}.png'),
      );
    });
  }
}

void _size(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app({
  String locale = 'en',
  double scale = 1,
  bool exchange = false,
  bool enabled = true,
  MapResource? initialPurchase,
  ResourceTradeOffersState? state,
  ValueChanged<DiplomacyActionView>? onAction,
  ValueChanged<String>? onRetry,
}) => LocalizedTestApp(
  locale: Locale(locale),
  theme: AonwTheme.dark,
  home: RepaintBoundary(
    key: const ValueKey('trade-golden'),
    child: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ResourceTradeEditor(
                counterpartPlayerId: 'player-2',
                state: state ?? testResourceTradeOffers(),
                exchange: exchange,
                initialPurchase: initialPurchase,
                enabled: enabled,
                onAction: onAction ?? (_) {},
                onRetry: onRetry,
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);
