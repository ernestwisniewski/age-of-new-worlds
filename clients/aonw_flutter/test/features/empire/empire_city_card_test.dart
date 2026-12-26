import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_sprite_thumbnail.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_entity_rows.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';

const _id = 'city-id';
final _focus = find.byKey(const ValueKey(('empire-city', _id)));
final _choose = find.byKey(const ValueKey(('empire-production', _id)));
final _idle = testCityView(id: _id, name: 'Roma');

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(
    () => frames.preload([
      MapSpriteCatalog.city(_idle),
      MapSpriteCatalog.city(_producing),
    ]),
  );

  testWidgets('city focus and production selection are separate actions', (
    tester,
  ) async {
    final selected = <String>[];
    final production = <String>[];
    await tester.pumpWidget(
      _app(onCity: selected.add, onProduction: production.add, food: 0),
    );
    final copy = tester.element(_focus).aonwL10n;
    expect(find.text('Roma'), findsOneWidget);
    expect(find.byType(AonwSpriteThumbnail), findsOneWidget);
    expect(find.text(copy.empireText('idle')), findsOneWidget);
    expect(find.text(copy.empireNoFoodDeposit), findsOneWidget);
    expect(find.text(copy.cityEconomyText('growthHalted')), findsNothing);
    expect(find.text(copy.empireChooseProduction), findsOneWidget);
    await tester.tap(_choose);
    expect(production, [_id]);
    expect(selected, isEmpty);
    await tester.tap(_focus);
    expect(selected, [_id]);
    expect(production, [_id]);
  });

  testWidgets('shows the reported values and current localized order', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(city: _producing, language: 'pl', onProduction: (_) => fail('busy')),
    );
    final copy = tester.element(_focus).aonwL10n;
    expect(
      find.textContaining(copy.presentationName('archer')),
      findsOneWidget,
    );
    expect(
      find.textContaining('${copy.productionText('invested')} 42'),
      findsOneWidget,
    );
    expect(find.text(copy.empireNoFoodDeposit), findsNothing);
    expect(_choose, findsNothing);
    for (final (label, amount) in [
      (copy.empireText('population'), 6),
      (copy.empireStatsCitiesProducing, 19),
      (copy.cityEconomyText('foodDeposit'), 8),
      (copy.empireText('science'), 13),
      (copy.empireStatsMetricGold, 37),
    ]) {
      expect(find.byTooltip('$label · $amount'), findsOneWidget);
      expect(find.text('$amount'), findsOneWidget);
    }
  });

  testWidgets(
    'read-only, missing and foreign cities have no production action',
    (tester) async {
      await tester.pumpWidget(_app());
      expect(_focus, findsOneWidget);
      expect(_choose, findsNothing);
      for (final other in [
        testCityView(id: 'missing'),
        testCityView(id: _id, ownerPlayerId: 'other'),
      ]) {
        await tester.pumpWidget(
          _app(city: other, onProduction: (_) => fail('unavailable')),
        );
        expect(_focus, findsNothing);
        expect(_choose, findsNothing);
        expect(find.text(other.name), findsNothing);
      }
    },
  );

  for (final language in ['de', 'en', 'es', 'fr', 'nl', 'pl']) {
    testWidgets('narrow cards wrap at 200% in $language', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final city in [_idle, _producing]) {
        await tester.pumpWidget(
          _app(
            city: city,
            food: 0,
            language: language,
            scale: 2,
            onProduction: (_) {},
          ),
        );
        await tester.pumpAndSettle();
        expect(_focus, findsOneWidget);
        if (city == _idle) {
          await tester.ensureVisible(_choose);
          await tester.pumpAndSettle();
          expect(_choose.hitTestable(), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}

Widget _app({
  CityView? city,
  String language = 'en',
  double scale = 1,
  int food = 8,
  ValueChanged<String>? onCity,
  ValueChanged<String>? onProduction,
}) => LocalizedTestApp(
  locale: Locale(language),
  theme: AonwTheme.dark,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            EmpireCityRow(
              shortcut: true,
              summary: EmpireCitySummaryView(
                cityId: _id,
                population: 6,
                buildings: 0,
                territoryHexes: 1,
                storedArtifacts: 0,
                producing: city?.ownedDetails?.productionQueue != null,
                food: food,
                production: 19,
                gold: 37,
                defense: 5,
                science: 13,
              ),
              player: testMapScene(cities: [city ?? _idle]).player,
              onCity: onCity ?? (_) => fail('Unexpected focus'),
              onProduction: onProduction,
            ),
          ],
        ),
      ),
    ),
  ),
);

final _producing = CityView(
  id: _id,
  ownerPlayerId: 'preview-player',
  name: 'Konstantynopol',
  center: (col: 1, row: 1),
  visibleControlledHexes: const [(col: 1, row: 1)],
  hitPoints: 10,
  ownedDetails: OwnedCityDetailsView(
    population: 6,
    storedFood: 0,
    maxHexes: 9,
    territoryRadius: 2,
    workedHexes: const [],
    preferredExpansionHex: null,
    productionQueue: CityProductionQueueView(
      targetKind: 'unit',
      target: 'archer',
      investedProduction: 42,
      resourceAllocation: const {},
    ),
  ),
);
