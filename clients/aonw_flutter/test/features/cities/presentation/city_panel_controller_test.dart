import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_artifacts_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_objectives_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_selection_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_structures_panel.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  testWidgets(
    'read-only toolbar opens every city inspection and closes to summary',
    (tester) async {
      final controller = CityPanelController();
      addTearDown(controller.dispose);
      final state = _state();
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              _panel(controller),
              Builder(
                builder: (context) => Row(
                  children: CitySelectionPanel.toolbarActions(
                    context,
                    state: state,
                    enabled: false,
                    onStartManagement: (_) => fail('Read-only management.'),
                    onCancelManagement: () => fail('Read-only management.'),
                    onOpenEconomy: () => controller.open(CityPanelView.economy),
                    onOpenStructures: () =>
                        controller.open(CityPanelView.structures),
                    onOpenObjectives: () =>
                        controller.open(CityPanelView.objectives),
                    onOpenArtifacts: () =>
                        controller.open(CityPanelView.artifacts),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final view in CityPanelView.values.where(
        (view) => view != CityPanelView.summary,
      )) {
        final open = _key('open-city-${view.name}');
        expect(open, findsOneWidget);
        await tester.tap(open);
        await tester.pumpAndSettle();
        expect(controller.value, view);
        final panelType = switch (view) {
          CityPanelView.economy => CityEconomyPanel,
          CityPanelView.structures => CityStructuresPanel,
          CityPanelView.objectives => CityObjectivesPanel,
          CityPanelView.artifacts => CityArtifactsPanel,
          CityPanelView.summary => throw StateError('No detail requested.'),
        };
        expect(find.byType(panelType), findsOneWidget);
        await tester.tap(_key('close-city-${view.name}'));
        await tester.pumpAndSettle();
        expect(controller.value, CityPanelView.summary);
        expect(find.byType(CitySelectionPanel), findsOneWidget);
        for (final detail in [
          'economy',
          'structures',
          'objectives',
          'artifacts',
        ]) {
          expect(_key('open-city-$detail'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'city panel follows replacement controller and detaches on disposal',
    (tester) async {
      final first = CityPanelController();
      final second = CityPanelController();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(_app(_panel(first)));
      first.open(CityPanelView.economy);
      await tester.pumpAndSettle();
      expect(find.byType(CityEconomyPanel), findsOneWidget);

      await tester.pumpWidget(_app(_panel(second)));
      await tester.pumpAndSettle();
      expect(find.byType(CitySelectionPanel), findsOneWidget);
      first.open(CityPanelView.artifacts);
      await tester.pumpAndSettle();
      expect(find.byType(CityArtifactsPanel), findsNothing);
      expect(find.byType(CitySelectionPanel), findsOneWidget);
      second.open(CityPanelView.economy);
      await tester.pumpAndSettle();
      expect(find.byType(CityEconomyPanel), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      second.open(CityPanelView.summary);
      first.open(CityPanelView.summary);
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'unavailable external inspection falls back without changing the controller',
    (tester) async {
      final controller = CityPanelController();
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);
      for (final view in [
        CityPanelView.artifacts,
        CityPanelView.structures,
        CityPanelView.economy,
      ]) {
        controller.open(view);
        notifications = 0;
        await tester.pumpWidget(
          _app(
            _panel(
              controller,
              state: const CityState(cityId: 'preview-city'),
              artifacts: const [],
              withStructures: false,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CitySelectionPanel), findsOneWidget);
        expect(find.text('Preview City'), findsOneWidget);
        expect(controller.value, view);
        expect(notifications, 0);
        expect(tester.takeException(), isNull);
      }
    },
  );

  test(
    'city shortcuts share inspection filtering for the selected owned city',
    () {
      final city = testCityView(
        visibleControlledHexes: const [(col: 1, row: 0)],
      );
      expect(
        CityPanel.storedArtifactsFor(
          city: city,
          artifacts: _artifacts,
        ).map((artifact) => artifact.id),
        ['stored'],
      );
      expect(
        CityPanel.objectivesFor(
          city: city,
          objectives: _objectives,
        ).map((objective) => objective.id),
        ['center', 'controlled'],
      );
      final foreign = testCityView(owned: false);
      expect(
        CityPanel.storedArtifactsFor(city: foreign, artifacts: _artifacts),
        isEmpty,
      );
      expect(
        CityPanel.objectivesFor(city: foreign, objectives: _objectives),
        isEmpty,
      );
    },
  );
}

Finder _key(String value) => find.byKey(ValueKey(value));

CityState _state() =>
    CityState(cityId: 'preview-city', inspection: testCityInspectionView());

Widget _panel(
  CityPanelController controller, {
  CityState? state,
  List<WorldArtifactView> artifacts = _artifacts,
  bool withStructures = true,
}) => CityPanel(
  controller: controller,
  state: state ?? _state(),
  city: testCityView(),
  artifacts: artifacts,
  objectives: _objectives,
  productionOptions: withStructures ? _productionOptions() : null,
  onInspectStructure: (_) {},
  enabled: false,
  showManagementActions: false,
  showInspectionActions: false,
  onToggleFoundingHex: (_) => fail('Read-only founding.'),
  onConfirmFounding: () => fail('Read-only founding.'),
  onCancelFounding: () => fail('Read-only founding.'),
  onStartManagement: (_) => fail('Read-only management.'),
  onCancelManagement: () => fail('Read-only management.'),
);

ProductionOptionsView _productionOptions() => ProductionOptionsView(
  stamp: testSessionStamp(),
  cityId: 'preview-city',
  currentTarget: null,
  investedProduction: 0,
  productionOverflow: 0,
  rushQuote: const ProductionRushQuoteView(
    production: 0,
    goldCost: 0,
    blocker: ProductionRejectionCodeView.productionQueueEmpty,
  ),
  buildings: const [],
  units: const [],
  projects: const [],
  wonders: const [],
  specializations: const [],
);

const _artifacts = [
  WorldArtifactView(
    id: 'stored',
    kind: WorldArtifactKindView.astronomersTablets,
    location: StoredArtifactLocationView('preview-city'),
  ),
  WorldArtifactView(
    id: 'other-city',
    kind: WorldArtifactKindView.ancientImperialCrown,
    location: StoredArtifactLocationView('other-city'),
  ),
  WorldArtifactView(
    id: 'carried',
    kind: WorldArtifactKindView.heroSword,
    location: CarriedArtifactLocationView('preview-commander'),
  ),
];

final _objectives = [
  for (final (id, coordinate) in [
    ('center', (col: 1, row: 1)),
    ('controlled', (col: 1, row: 0)),
    ('outside', (col: 2, row: 1)),
  ])
    MapObjectiveView(
      id: id,
      type: MapObjectiveType.ruins,
      coordinate: coordinate,
      requiredHoldTurns: 3,
      victoryPoints: 5,
      goldPerTurn: 2,
    ),
];

Widget _app(Widget child) => LocalizedTestApp(
  theme: AonwTheme.dark,
  home: Scaffold(body: child),
);
