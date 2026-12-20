import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/presentation/production_choice_card.dart';
import 'package:aonw_flutter/features/production/presentation/production_unit_choice.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([const SpriteFrameId('unit.warrior.idle.0')]);
    for (final (family, path) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
  });
  testWidgets('one unit row chooses an affordable exact resource option', (
    tester,
  ) async {
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(_app(actions, affordable: {1}));
    expect(find.byType(ProductionChoiceCard), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Produce'));
    final action = actions.single as StartUnitProductionActionView;
    expect(action.resourceOptionIndex, 1);
    expect(action.cityId, 'rome');
    expect(action.unit, VisibleUnitKind.warrior);
  });

  testWidgets(
    'unaffordable variants explain the block without sending an order',
    (tester) async {
      final actions = <ProductionActionView>[];
      await tester.pumpWidget(_app(actions, affordable: {1}));
      await _choose(tester, 'Iron 2');
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Produce'),
      );
      expect(button.onPressed, isNull);
      expect(find.text('Required resources are missing.'), findsOneWidget);
      expect(actions, isEmpty);
    },
  );

  testWidgets(
    'selected costs survive reordered query options and revalidate affordability',
    (tester) async {
      final actions = <ProductionActionView>[];
      await tester.pumpWidget(_app(actions));
      await _choose(tester, 'Coal 3');
      await tester.pumpWidget(_app(actions, resources: [_coal, _iron]));
      await tester.tap(find.widgetWithText(FilledButton, 'Produce'));
      expect(
        (actions.single as StartUnitProductionActionView).resourceOptionIndex,
        0,
      );
      await tester.pumpWidget(
        _app(actions, resources: [_coal, _iron], affordable: {1}),
      );
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Produce'))
            .onPressed,
        isNull,
      );
      expect(actions.length, 1);
    },
  );

  testWidgets('an open menu keeps resource identity when the query reorders', (
    tester,
  ) async {
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(_app(actions));
    await tester.tap(find.byType(DropdownButton<Map<MapResource, int>>));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(actions, resources: [_coal, _iron]));
    await tester.tap(find.text('Coal 3').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Produce'));
    expect(
      (actions.single as StartUnitProductionActionView).resourceOptionIndex,
      0,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('an open menu safely discards a removed resource choice', (
    tester,
  ) async {
    final actions = <ProductionActionView>[];
    const oil = {MapResource.oil: 1};
    await tester.pumpWidget(
      _app(actions, resources: [_iron, _coal, oil], affordable: {0, 1, 2}),
    );
    await tester.tap(find.byType(DropdownButton<Map<MapResource, int>>));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(actions, resources: [_iron, _coal]));
    await tester.tap(find.text('Oil 1').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(actions, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Produce'));
    expect(
      (actions.single as StartUnitProductionActionView).resourceOptionIndex,
      0,
    );
  });

  testWidgets('pending command disables resource changes and producing', (
    tester,
  ) async {
    await tester.pumpWidget(_app([], enabled: false));
    expect(
      tester
          .widget<DropdownButton<Map<MapResource, int>>>(
            find.byType(DropdownButton<Map<MapResource, int>>),
          )
          .onChanged,
      isNull,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Produce'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('no-resource units preserve the absent index', (tester) async {
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(_app(actions, resources: []));
    expect(find.byType(DropdownButton<Map<MapResource, int>>), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Produce'));
    expect(
      (actions.single as StartUnitProductionActionView).resourceOptionIndex,
      isNull,
    );
  });

  testWidgets('city change resets the local variant preference', (
    tester,
  ) async {
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(_app(actions));
    await _choose(tester, 'Coal 3');
    await tester.pumpWidget(_app(actions, cityId: 'athens'));
    await tester.tap(find.widgetWithText(FilledButton, 'Produce'));
    final action = actions.single as StartUnitProductionActionView;
    expect(action.cityId, 'athens');
    expect(action.resourceOptionIndex, 0);
  });

  testWidgets('resource picker fits a phone with 200 percent text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app([], scale: 2));
    await _choose(tester, 'Coal 3');
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(DropdownButton<Map<MapResource, int>>)).height,
      greaterThanOrEqualTo(48),
    );
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets('resource variants golden at ${scale}x text', (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_app([], scale: scale, affordable: {1}));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ProductionUnitChoice),
        matchesGoldenFile(
          'goldens/production_unit_variants_${scale.toInt()}.png',
        ),
      );
    });
  }
}

Future<void> _choose(WidgetTester tester, String label) async {
  await tester.tap(find.byType(DropdownButton<Map<MapResource, int>>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

const _iron = {MapResource.iron: 2};
const _coal = {MapResource.coal: 3};

Widget _app(
  List<ProductionActionView> actions, {
  List<Map<MapResource, int>> resources = const [_iron, _coal],
  Set<int> affordable = const {0, 1},
  bool enabled = true,
  String cityId = 'rome',
  double scale = 1,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: SingleChildScrollView(
        child: SizedBox(
          width: 360,
          child: ProductionUnitChoice(
            unit: UnitProductionOptionView(
              option: const ProductionOptionView(
                target: UnitProductionTargetView(VisibleUnitKind.warrior),
                cost: 20,
                blocker: null,
                forecast: ProductionForecastView(
                  investedProduction: 0,
                  productionPerTurn: 5,
                  estimatedTurns: 4,
                  projectOutput: null,
                  spawnBlocked: false,
                ),
                availability: ProductionAvailabilityView(
                  requiredTechnology: null,
                  technologyUnlocked: true,
                  completedInCity: false,
                ),
              ),
              resourceOptions: resources,
              affordableResourceOptionIndices: affordable,
            ),
            cityId: cityId,
            active: false,
            enabled: enabled,
            onAction: actions.add,
            onDetails: (_) {},
          ),
        ),
      ),
    ),
  ),
);
