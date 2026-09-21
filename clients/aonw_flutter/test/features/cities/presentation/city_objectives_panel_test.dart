import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_objectives_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'city_economy_fixture.dart';

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([MapSpriteCatalog.cityFrame(visualLevel: 0)]);
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  testWidgets(
    'city associates objectives with own territory and clears private inspection',
    (tester) async {
      Widget selection({bool owned = true, bool inspected = true}) =>
          economyTestApp(
            child: CityPanel(
              city: testCityView(
                owned: owned,
                visibleControlledHexes: const [(col: 2, row: 1)],
              ),
              state: CityState(
                cityId: 'preview-city',
                inspection: inspected ? testCityInspectionView() : null,
              ),
              objectives: objectives,
              objectiveProgress: progress,
              playerNames: const {'preview-player': 'Aleksandra'},
              enabled: false,
              onToggleFoundingHex: (_) => fail('read only'),
              onConfirmFounding: () => fail('read only'),
              onCancelFounding: () => fail('read only'),
              onStartManagement: (_) => fail('read only'),
              onCancelManagement: () => fail('read only'),
            ),
          );
      await tester.pumpWidget(selection());
      await tester.pumpAndSettle();
      final open = find.byKey(const ValueKey('open-city-objectives'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      final panel = tester.widget<CityObjectivesPanel>(
        find.byType(CityObjectivesPanel),
      );
      expect(panel.objectives.map((o) => o.id), ['center', 'territory']);
      expect(find.textContaining('Completed'), findsOneWidget);
      await tester.pumpWidget(selection(inspected: false));
      expect(find.byType(CityObjectivesPanel), findsNothing);
      expect(find.textContaining('Aleksandra'), findsNothing);
      await tester.pumpWidget(selection(owned: false));
      expect(open, findsNothing);
    },
  );

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [
      const Size(390, 844),
      const Size(1024, 768),
      const Size(1440, 900),
    ]) {
      testWidgets('city objectives $language ${size.width} at 200%', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          economyTestApp(locale: language, scale: 2, child: _panel()),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('close-city-objectives')).hitTestable(),
          findsOneWidget,
        );
        final last = find.byKey(const ValueKey(('objective', 'outside')));
        await tester.scrollUntilVisible(
          last,
          120,
          scrollable: find.byType(Scrollable).last,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final sample in [
    (name: 'phone', size: const Size(390, 844), locale: 'pl'),
    (name: 'tablet', size: const Size(1024, 768), locale: 'de'),
    (name: 'desktop', size: const Size(1440, 900), locale: 'en'),
  ]) {
    testWidgets('city objectives golden ${sample.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = sample.size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        economyTestApp(locale: sample.locale, child: _panel()),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('city-economy-golden')),
        matchesGoldenFile('goldens/city_objectives_${sample.name}.png'),
      );
    });
  }
}

Widget _panel() => CityObjectivesPanel(
  cityName: 'Riverwatch',
  objectives: objectives,
  progress: progress,
  playerNames: const {'preview-player': 'Aleksandra'},
  onClose: () {},
);

const objectives = [
  MapObjectiveView(
    id: 'center',
    type: MapObjectiveType.ruins,
    coordinate: (col: 1, row: 1),
    requiredHoldTurns: 3,
    victoryPoints: 5,
    goldPerTurn: 2,
  ),
  MapObjectiveView(
    id: 'territory',
    type: MapObjectiveType.holySite,
    coordinate: (col: 2, row: 1),
    requiredHoldTurns: 3,
    victoryPoints: 7,
    goldPerTurn: 0,
  ),
  MapObjectiveView(
    id: 'outside',
    type: MapObjectiveType.strategicPass,
    coordinate: (col: 3, row: 1),
    requiredHoldTurns: 2,
    victoryPoints: 1,
    goldPerTurn: 1,
  ),
];
const progress = [
  MapObjectiveProgressView(
    objectiveId: 'center',
    status: MapObjectiveStatusView.completed,
    controllerPlayerId: 'preview-player',
    holdTurns: 5,
  ),
  MapObjectiveProgressView(
    objectiveId: 'territory',
    status: MapObjectiveStatusView.contested,
    controllerPlayerId: null,
    holdTurns: 0,
  ),
  MapObjectiveProgressView(
    objectiveId: 'outside',
    status: MapObjectiveStatusView.holding,
    controllerPlayerId: 'preview-player',
    holdTurns: 0,
  ),
];
