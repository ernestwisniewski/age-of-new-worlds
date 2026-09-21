import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_artifacts_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/read_model/city_economy_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'city_economy_fixture.dart';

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

  testWidgets('reads stored artifacts only for the inspected owned city', (
    tester,
  ) async {
    Widget selection({bool owned = true, bool inspected = true}) =>
        economyTestApp(
          child: CityPanel(
            city: testCityView(owned: owned),
            artifacts: _artifacts,
            state: CityState(
              cityId: 'preview-city',
              inspection: inspected ? testCityInspectionView() : null,
            ),
            onToggleFoundingHex: (_) => fail('read only'),
            onConfirmFounding: () => fail('read only'),
            onCancelFounding: () => fail('read only'),
            onStartManagement: (_) => fail('read only'),
            onCancelManagement: () => fail('read only'),
            enabled: false,
          ),
        );
    await tester.pumpWidget(selection());
    await tester.pumpAndSettle();
    final open = find.byKey(const ValueKey('open-city-artifacts'));
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    final panel = tester.widget<CityArtifactsPanel>(
      find.byType(CityArtifactsPanel),
    );
    expect(panel.artifacts.map((a) => a.id), ['crown']);
    await tester.pumpWidget(selection(inspected: false));
    expect(find.byType(CityArtifactsPanel), findsNothing);
    expect(open, findsNothing);
    await tester.pumpWidget(selection(owned: false));
    expect(open, findsNothing);
    expect(find.textContaining('Ancient Imperial Crown'), findsNothing);
  });

  testWidgets(
    'renders supplied city contribution without deriving type bonuses',
    (tester) async {
      await tester.pumpWidget(economyTestApp(child: _panel()));
      await tester.pumpAndSettle();
      expect(find.text('Gold +37'), findsOneWidget);
      expect(find.text('Defense +11'), findsOneWidget);
      expect(find.text('+2'), findsOneWidget);
    },
  );

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [
      const Size(390, 844),
      const Size(1024, 768),
      const Size(1440, 900),
    ]) {
      testWidgets('stored artifacts $language ${size.width} at 200%', (
        tester,
      ) async {
        _size(tester, size);
        await tester.pumpWidget(
          economyTestApp(locale: language, scale: 2, child: _panel()),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('close-city-artifacts')).hitTestable(),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(
          find.text('+2'),
          100,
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
    testWidgets('stored artifacts golden ${sample.name}', (tester) async {
      _size(tester, sample.size);
      await tester.pumpWidget(
        economyTestApp(locale: sample.locale, child: _panel()),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('city-economy-golden')),
        matchesGoldenFile('goldens/city_artifacts_${sample.name}.png'),
      );
    });
  }
}

void _size(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _panel() {
  final base = detailedEconomy();
  return CityArtifactsPanel(
    cityName: 'Riverwatch',
    artifacts: [_artifacts.first],
    economy: CityEconomyView(
      stamp: base.stamp,
      cityId: base.cityId,
      sources: const [
        CityEconomySourceView(
          kind: CityEconomySourceKindView.artifact,
          count: 1,
          value: YieldValueView(food: 0, production: 0, gold: 37, defense: 11),
        ),
      ],
      grossYield: base.grossYield,
      netYield: base.netYield,
      growth: base.growth,
      science: base.science,
      cohesion: base.cohesion,
      maxControlledHexes: base.maxControlledHexes,
      project: base.project,
    ),
    onClose: () {},
  );
}

const _artifacts = [
  WorldArtifactView(
    id: 'crown',
    kind: WorldArtifactKindView.ancientImperialCrown,
    location: StoredArtifactLocationView('preview-city'),
  ),
  WorldArtifactView(
    id: 'another-city',
    kind: WorldArtifactKindView.merchantsSeal,
    location: StoredArtifactLocationView('other-city'),
  ),
  WorldArtifactView(
    id: 'carried',
    kind: WorldArtifactKindView.heroSword,
    location: CarriedArtifactLocationView('preview-commander'),
  ),
];
