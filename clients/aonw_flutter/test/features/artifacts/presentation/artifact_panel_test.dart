import 'package:aonw_flutter/features/artifacts/application/artifact_state.dart';
import 'package:aonw_flutter/features/artifacts/presentation/artifact_panel.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  testWidgets('lost trade contact requires a new explicit target selection', (
    tester,
  ) async {
    final city = testCityView(center: (col: 0, row: 0));
    const artifact = WorldArtifactView(
      id: 'stored',
      kind: WorldArtifactKindView.templeReliquary,
      location: StoredArtifactLocationView('preview-city'),
    );
    final actions = <ArtifactActionView>[];
    Widget panel(List<String> contacts) => _app(
      ArtifactPanel(
        state: const ArtifactState(),
        player: testMapScene(
          cities: [city],
          artifacts: const [artifact],
          diplomaticCounterpartPlayerIds: contacts,
        ).player,
        coordinate: city.center,
        unit: null,
        city: city,
        onAction: actions.add,
      ),
    );
    await tester.pumpWidget(panel(['first', 'second']));
    await tester.pumpAndSettle();
    expect(find.text('first'), findsNothing);
    final trade = find.byKey(const ValueKey(('trade-artifact', 'stored')));
    final previousOffer = tester.widget<OutlinedButton>(trade).onPressed!;
    await tester.enterText(
      find.byKey(const ValueKey(('artifact-trade-gold', 'stored'))),
      '9',
    );
    await tester.pump();
    previousOffer();
    expect(actions, isEmpty);
    expect(find.textContaining('and 9 gold immediately.'), findsOneWidget);
    final previousTarget = tester.widget<OutlinedButton>(trade).onPressed!;
    final target = find.byKey(
      const ValueKey(('artifact-trade-target', 'stored')),
    );
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(Navigator.canPop(tester.element(target)), isTrue);
    await tester.pumpWidget(panel(['second']));
    await tester.pumpAndSettle();
    expect(Navigator.canPop(tester.element(target)), isFalse);
    previousTarget();
    expect(actions, isEmpty);
    expect(tester.widget<OutlinedButton>(trade).onPressed, isNull);
    expect(find.textContaining('and 9 gold immediately.'), findsNothing);
    await tester.pumpWidget(panel(['first', 'second']));
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(trade).onPressed, isNull);
    await tester.pumpWidget(panel(['second']));
    await tester.pumpAndSettle();
    expect(actions, isEmpty);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undisclosed participant').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(trade);
    await tester.pumpAndSettle();
    await tester.tap(trade);
    final sent = actions.single as TradeArtifactActionView;
    expect(sent.targetPlayerId, 'second');
    expect(sent.offeredGold, 9);
    expect(sent.offeredArtifactId, 'stored');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a gift requires a valid amount and an actionable city', (
    tester,
  ) async {
    final city = testCityView(center: (col: 0, row: 0));
    final player = testMapScene(
      cities: [city],
      artifacts: const [
        WorldArtifactView(
          id: 'stored',
          kind: WorldArtifactKindView.templeReliquary,
          location: StoredArtifactLocationView('preview-city'),
        ),
      ],
      diplomaticCounterpartPlayerIds: const ['hidden-id'],
    ).player;
    final actions = <ArtifactActionView>[];
    Widget panel({required bool editable}) => _app(
      ArtifactPanel(
        state: const ArtifactState(),
        player: player,
        coordinate: city.center,
        unit: null,
        city: city,
        showTradeActions: editable,
        onAction: actions.add,
      ),
    );
    final gold = find.byKey(const ValueKey(('artifact-trade-gold', 'stored')));
    final trade = find.byKey(const ValueKey(('trade-artifact', 'stored')));
    final summary = find.byKey(
      const ValueKey(('artifact-transfer-summary', 'stored')),
    );
    await tester.pumpWidget(panel(editable: true));
    for (final amount in ['', '9999999999999999999999999999999999']) {
      await tester.enterText(gold, amount);
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(trade).onPressed, isNull);
      expect(summary, findsNothing);
    }
    await tester.enterText(gold, '0');
    await tester.pumpAndSettle();
    expect(summary, findsOneWidget);
    expect(find.textContaining('0 gold'), findsNothing);
    expect(find.textContaining('hidden-id'), findsNothing);
    final offer = tester.widget<OutlinedButton>(trade).onPressed!;
    offer();
    expect((actions.single as TradeArtifactActionView).offeredGold, 0);
    await tester.pumpWidget(panel(editable: false));
    await tester.pumpAndSettle();
    expect(trade, findsNothing);
    expect(gold, findsNothing);
    offer();
    expect(actions, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows exact excavation state and dispatches its unit', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    ArtifactActionView? dispatched;
    final unit = testVisibleUnit(canExcavateArtifact: true);
    const artifact = WorldArtifactView(
      id: 'artifact-crown',
      kind: WorldArtifactKindView.ancientImperialCrown,
      location: MapArtifactLocationView((col: 0, row: 0)),
    );
    final player = testMapScene(
      units: [unit],
      artifacts: const [artifact],
    ).player;

    await tester.pumpWidget(
      _app(
        ArtifactPanel(
          state: const ArtifactState(),
          player: player,
          coordinate: unit.coordinate,
          unit: unit,
          city: null,
          onAction: (action) => dispatched = action,
        ),
      ),
    );

    expect(
      find.textContaining('Ancient Imperial Crown · On the map'),
      findsOneWidget,
    );
    expect(find.textContaining('0, 0'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('start-artifact-excavation')));
    expect(dispatched, isA<StartArtifactExcavationActionView>());
    expect((dispatched! as StartArtifactExcavationActionView).unitId, unit.id);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('stores and trades only exact projected artifacts', (
    tester,
  ) async {
    final city = testCityView(center: (col: 0, row: 0));
    final unit = testVisibleUnit(
      carriedArtifactId: 'artifact-carried',
      canStoreArtifact: true,
    );
    const carried = WorldArtifactView(
      id: 'artifact-carried',
      kind: WorldArtifactKindView.heroSword,
      location: CarriedArtifactLocationView('preview-commander'),
    );
    const stored = WorldArtifactView(
      id: 'artifact-stored',
      kind: WorldArtifactKindView.merchantsSeal,
      location: StoredArtifactLocationView('preview-city'),
    );
    final player = testMapScene(
      units: [unit],
      cities: [city],
      artifacts: const [carried, stored],
      diplomaticCounterpartPlayerIds: const ['player-two'],
    ).player;
    final dispatched = <ArtifactActionView>[];

    await tester.pumpWidget(
      _app(
        ArtifactPanel(
          state: const ArtifactState(),
          player: player,
          coordinate: city.center,
          unit: unit,
          city: city,
          onAction: dispatched.add,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('store-artifact-in-city')));
    final gold = find.byKey(
      const ValueKey(('artifact-trade-gold', 'artifact-stored')),
    );
    await tester.enterText(gold, '7');
    final tradeControl = find.byKey(
      const ValueKey(('trade-artifact', 'artifact-stored')),
    );
    await tester.ensureVisible(tradeControl);
    await tester.pumpAndSettle();
    await tester.tap(tradeControl);

    expect(dispatched.first, isA<StoreArtifactInCityActionView>());
    expect((dispatched.first as StoreArtifactInCityActionView).cityId, city.id);
    final trade = dispatched.last as TradeArtifactActionView;
    expect(trade.targetPlayerId, 'player-two');
    expect(trade.offeredArtifactId, 'artifact-stored');
    expect(trade.offeredGold, 7);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(Widget child) => LocalizedTestApp(
  home: Scaffold(
    body: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
      child: SingleChildScrollView(child: child),
    ),
  ),
);
