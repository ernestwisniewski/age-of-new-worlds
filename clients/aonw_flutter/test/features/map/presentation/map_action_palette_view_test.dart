import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_action_palette_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/generated/aonw_localizations_en.dart';
import 'package:aonw_flutter/l10n/generated/aonw_localizations_pl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test('the route label only shows the localized engine turn estimate', () {
    final route = testRoutePlanView();
    final scene = testMapScene(units: [testVisibleUnit()]);

    final view = buildMapActionPaletteView(
      interaction: MapInteractionState(
        selectedUnitId: route.unitId,
        selected: route.target,
        moveTargeting: true,
        route: route,
      ),
      player: scene.player,
      l10n: AonwLocalizationsPl(),
    );

    expect(view, isA<MapMovePreviewPillView>());
    final move = view! as MapMovePreviewPillView;
    expect(move.label, '1 tura');
    expect(move.coordinate, route.destination);
    expect(move.warning, isFalse);
  });

  test('a stale, rejected or foreign route never shows a turn estimate', () {
    final player = testMapScene(units: [testVisibleUnit()]).player;
    final route = testRoutePlanView();
    final selected = MapInteractionState(
      selected: route.target,
      selectedUnitId: route.unitId,
      route: route,
      moveTargeting: true,
    );
    for (final invalid in [
      selected.copyWith(moveTargeting: false),
      selected.copyWith(selected: (col: 1, row: 1)),
      selected.copyWith(selectedUnitId: 'other'),
      selected.copyWith(
        route: testRoutePlanView(stamp: testSessionStamp(revision: 1)),
      ),
      selected.copyWith(
        movementError: const MapMovementFailure(
          MapMovementFailureViewCode.requestFailed,
        ),
      ),
    ]) {
      expect(
        buildMapActionPaletteView(
          interaction: invalid,
          player: player,
          l10n: AonwLocalizationsPl(),
        ),
        isNull,
      );
    }
  });

  test('worker palette takes priority and exposes only queried options', () {
    const unitId = 'worker-1';
    const coordinate = (col: 1, row: 1);
    final scene = testMapScene(
      units: [
        testVisibleUnit(
          id: unitId,
          coordinate: coordinate,
          kind: VisibleUnitKind.worker,
        ),
      ],
    );
    final options = WorkerOptionsView(
      stamp: testSessionStamp(),
      unitId: unitId,
      coordinate: coordinate,
      improvements: const [
        WorkerImprovementOptionView(
          improvement: FieldImprovementKind.farm,
          buildTurns: 2,
        ),
        WorkerImprovementOptionView(
          improvement: FieldImprovementKind.mine,
          buildTurns: 3,
        ),
      ],
      canAssign: true,
      canBuildRoad: true,
      automation: null,
    );

    final view = buildMapActionPaletteView(
      interaction: MapInteractionState(
        route: testRoutePlanView(),
        selectedUnitId: unitId,
        worker: WorkerState(
          unitId: unitId,
          options: options,
          actionsOpen: true,
          previewedImprovement: FieldImprovementKind.mine,
        ),
      ),
      player: scene.player,
      l10n: AonwLocalizationsEn(),
    );

    expect(view, isA<MapWorkerActionPaletteView>());
    final worker = view! as MapWorkerActionPaletteView;
    expect(worker.coordinate, coordinate);
    expect(worker.options.map((option) => option.improvement), [
      FieldImprovementKind.farm,
      FieldImprovementKind.mine,
    ]);
    expect(worker.options.map((option) => option.turnLabel), [
      '2 turns',
      '3 turns',
    ]);
    expect(worker.previewedImprovement, FieldImprovementKind.mine);
    expect(worker.confirmLabel, 'Confirm improvement · Mine');
  });

  test(
    'worker facts are localized and a withdrawn preview is not confirmed',
    () {
      final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
      final scene = testMapScene(units: [unit]);
      final options = _workerOptions(unit);
      MapWorkerActionPaletteView palette(FieldImprovementKind preview) =>
          buildMapActionPaletteView(
                interaction: _selection(options, preview),
                player: scene.player,
                l10n: AonwLocalizationsPl(),
              )!
              as MapWorkerActionPaletteView;

      final current = palette(FieldImprovementKind.farm);
      expect(current.previewedOption, same(current.options.single));
      expect(current.previewedOption!.recommended, isTrue);
      expect(current.previewedOption!.benefitLabel, 'Żywność +2 · Złoto -1');
      expect(current.previewedOption!.turnLabel, '2 tury');
      final changed = palette(FieldImprovementKind.mine);
      expect(changed.options.single.improvement, FieldImprovementKind.farm);
      expect(changed.previewedOption, isNull);
      expect(changed.previewedImprovement, isNull);
      expect(changed.confirmLabel, 'Wybierz');
    },
  );

  test(
    'stale or blocked options cannot reveal a worker palette or route ETA',
    () {
      final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
      final scene = testMapScene(units: [unit]);
      for (final options in [
        _workerOptions(unit, stamp: testSessionStamp(revision: 1)),
        _workerOptions(unit, stamp: testSessionStamp(stateDigest: 'a' * 64)),
        _workerOptions(
          testVisibleUnit(
            kind: VisibleUnitKind.worker,
            coordinate: (col: 2, row: 1),
          ),
        ),
        _workerOptions(unit, blockedOnly: true),
      ]) {
        expect(
          buildMapActionPaletteView(
            interaction: _selection(options, FieldImprovementKind.farm),
            player: scene.player,
            l10n: AonwLocalizationsEn(),
          ),
          isNull,
        );
      }
    },
  );

  test('suppresses route ETA while a founding draft owns the map', () {
    final scene = testMapScene();
    final options = testCityFoundingOptionsView();

    final view = buildMapActionPaletteView(
      interaction: MapInteractionState(
        route: testRoutePlanView(),
        city: CityState(
          founderUnitId: options.founderUnitId,
          foundingOptions: options,
        ),
      ),
      player: scene.player,
      l10n: AonwLocalizationsEn(),
    );

    expect(view, isNull);
  });

  test('suppresses route ETA while city management owns the map', () {
    final scene = testMapScene();

    final view = buildMapActionPaletteView(
      interaction: MapInteractionState(
        route: testRoutePlanView(),
        city: CityState(
          cityId: 'preview-city',
          inspection: testCityInspectionView(),
          managementMode: CityManagementMode.expansion,
        ),
      ),
      player: scene.player,
      l10n: AonwLocalizationsEn(),
    );

    expect(view, isNull);
  });
}

MapInteractionState _selection(
  WorkerOptionsView options,
  FieldImprovementKind preview,
) => MapInteractionState(
  selectedUnitId: options.unitId,
  route: testRoutePlanView(unitId: options.unitId),
  worker: WorkerState(
    unitId: options.unitId,
    options: options,
    actionsOpen: true,
    previewedImprovement: preview,
  ),
);

WorkerOptionsView _workerOptions(
  VisibleUnitView unit, {
  SessionStampView? stamp,
  bool blockedOnly = false,
}) => WorkerOptionsView(
  stamp: stamp ?? testSessionStamp(),
  unitId: unit.id,
  coordinate: unit.coordinate,
  improvements: blockedOnly
      ? const []
      : const [
          WorkerImprovementOptionView(
            improvement: FieldImprovementKind.farm,
            buildTurns: 2,
            recommended: true,
            yieldDelta: YieldValueView(
              food: 2,
              production: 0,
              gold: -1,
              defense: 0,
            ),
          ),
        ],
  blockedImprovements: const [
    WorkerBlockedImprovementView(
      improvement: FieldImprovementKind.mine,
      reason: WorkerImprovementBlockView.requiresTerrain,
    ),
  ],
  canAssign: false,
  canBuildRoad: false,
  automation: null,
);
