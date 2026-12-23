import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/hex_inspection_test_fixture.dart';
import '../../../../support/localized_test_app.dart';
import '../../../../support/map_target_feedback_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';

enum ToolbarSelectionSample { soldier, worker, city, hex }

/// Real selection/query/command workflows, without an animated Flame viewport.
final class SelectionToolbarFixture {
  SelectionToolbarFixture(
    this.sample, {
    ActiveUnitOrderView? activeOrder,
    QueuedUnitMoveView? queuedMove,
    bool canHeal = true,
    bool isTurnSkipped = false,
    UnitActionKindView rejectedAction = UnitActionKindView.fortify,
    bool? movementTargetingAvailable,
    bool hasKnownHealth = true,
    (int, int)? selectedHealth,
    UnitAttackOptionsView attack = const UnitAttackOptionsView.unavailable(),
    String? unitName,
    WorkerJobView? workerJob,
    String? carriedArtifactId,
    List<WorldArtifactView> artifacts = const [],
    List<VisibleUnitView> additionalUnits = const [],
    MapFogView? fog,
  }) {
    unit = VisibleUnitView(
      id: 'toolbar-unit',
      ownerPlayerId: 'preview-player',
      kind: sample == ToolbarSelectionSample.worker
          ? VisibleUnitKind.worker
          : VisibleUnitKind.warrior,
      name:
          unitName ??
          (sample == ToolbarSelectionSample.worker ? 'Marcus' : 'Legio I'),
      coordinate: (col: 0, row: 0),
      movementUnits: 12,
      posture: switch (activeOrder?.kind) {
        ActiveUnitOrderKindView.healing ||
        ActiveUnitOrderKindView.fortification => VisibleUnitPosture.fortified,
        _ => VisibleUnitPosture.active,
      },
      hitPoints: hasKnownHealth ? 8 : null,
      maximumHitPoints: hasKnownHealth ? 10 : null,
      workerBuildCharges: 3,
      workerJob: workerJob,
      carriedArtifactId: carriedArtifactId,
    );
    city = testCityView(
      name: 'Kraków',
      population: 6,
      visibleControlledHexes: const [(col: 1, row: 1), (col: 1, row: 0)],
    );
    final base = testMapScene(
      cols: 4,
      rows: 4,
      artifacts: artifacts,
      units: [if (_isUnit) unit, ...additionalUnits],
      cities: sample == ToolbarSelectionSample.city ? [city] : [],
    );
    scene = fog == null
        ? base
        : base.withPlayer(targetFeedbackPlayer(base.player, fog: fog));
    inspection = FakeHexInspectionSession(scene: scene);
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(
        unitId: unit.id,
        hasQueuedPath: queuedMove != null,
        availableMovementUnits: movementTargetingAvailable == false ? 0 : 12,
      ),
      routeResult: testRoutePlanView(unitId: unit.id),
      cityInspection: testCityInspectionView(),
      workerOptionsResult: _workerOptions(),
      unitActionResult: UnitActionResultView.rejected(
        action: rejectedAction,
        unitId: unit.id,
        code: UnitActionRejectionCodeView.unitBusy,
      ),
      unitActionOptionsResult: UnitActionOptionsView(
        stamp: testSessionStamp(),
        unitId: unit.id,
        canFortify: true,
        canSkip: true,
        canCancel: true,
        canHeal: canHeal,
        hitPoints: selectedHealth?.$1,
        maximumHitPoints: selectedHealth?.$2,
        attack: attack,
        activeOrders: [?activeOrder],
        queuedMove: queuedMove,
        fortifyRejectionCode: null,
        skipRejectionCode: null,
        cancelRejectionCode: null,
        isTurnSkipped: isTurnSkipped,
        hasCancelableOrder:
            activeOrder != null || queuedMove != null || isTurnSkipped,
        movementUnits: 12,
        maximumMovementUnits: 12,
        movementUnitsPerPoint: 2,
      ),
      workerResult: const WorkerCommandResultView.rejected(
        rejectionCode: WorkerRejectionCodeView.workerUnavailable,
      ),
    );
    controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        session,
        hexInspection: inspection,
      ),
    );
  }

  final ToolbarSelectionSample sample;
  late final VisibleUnitView unit;
  late final CityView city;
  late final MapScene scene;
  late final FakeGameSession session;
  late final FakeHexInspectionSession inspection;
  late final MapPresentationController controller;

  WorkerOptionsView _workerOptions() => WorkerOptionsView(
    stamp: testSessionStamp(),
    unitId: unit.id,
    coordinate: unit.coordinate,
    improvements: const [
      WorkerImprovementOptionView(
        improvement: FieldImprovementKind.farm,
        buildTurns: 3,
      ),
      WorkerImprovementOptionView(
        improvement: FieldImprovementKind.mine,
        buildTurns: 4,
      ),
    ],
    canAssign: true,
    canBuildRoad: true,
    automation: const WorkerAutomationOptionView(
      target: (col: 1, row: 0),
      action: ImproveWorkerAutomationActionView(
        improvement: FieldImprovementKind.farm,
      ),
      movementCostUnits: 4,
      metrics: WorkerAutomationMetricsView(
        tilesExamined: 2,
        legalityEvaluations: 2,
        routesPlanned: 1,
      ),
    ),
  );

  bool get _isUnit =>
      sample == ToolbarSelectionSample.soldier ||
      sample == ToolbarSelectionSample.worker;
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('en'),
    double textScale = 2,
    bool hasMenu = false,
  }) async {
    addTearDown(controller.dispose);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final frames = SpriteFrames.createScope();
    addTearDown(frames.dispose);
    await tester.runAsync(
      () => frames.preload([
        if (_isUnit)
          MapSpriteCatalog.idleUnitSequence(unit.kind).frame(0)
        else if (sample == ToolbarSelectionSample.city)
          MapSpriteCatalog.city(city)
        else
          MapSpriteCatalog.terrainFrame(
            scene.map.tileAt((col: 2, row: 0))!.displayTerrain,
          ),
      ]),
    );
    await controller.load();
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: locale,
        theme: AonwTheme.dark,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: RepaintBoundary(
              key: const ValueKey('selection-toolbar-golden'),
              child: Scaffold(
                body: AonwHudFrame(
                  hasMenu: hasMenu,
                  hasGuide: false,
                  child: _SelectionDock(fixture: this),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (_isUnit) {
      controller.selectUnit(unit.id);
    } else if (sample == ToolbarSelectionSample.city) {
      controller.selectCity(city.id);
    } else {
      controller.select((col: 2, row: 0));
    }
    await tester.pumpAndSettle();
  }
}

final class _SelectionDock extends StatelessWidget {
  const _SelectionDock({required this.fixture});
  final SelectionToolbarFixture fixture;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: fixture.controller,
    builder: (context, _) {
      final ready = fixture.ready;
      return TurnPresentationOverlays(
        turn: ready.recipient.turnView,
        turnMode: ready.recipient.turnMode,
        action: ready.turnAction,
        localAiTurn: ready.localAiTurn,
        onPrimaryAction: () async {},
        selection: MapSelectionOverlay(
          scene: ready.scene,
          interaction: ready.interaction,
          controller: fixture.controller,
        ),
      );
    },
  );
}
