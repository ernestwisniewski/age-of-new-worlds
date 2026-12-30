import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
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
import 'map_withdrawal_fixture.dart';

enum ToolbarSelectionSample { soldier, worker, city, hex }

const toolbarCitySupply = ArmySupplyView(
  status: ArmySupplyStatusView.city,
  source: (col: 1, row: 0),
  distance: 1,
  range: 2,
  recoveryPerTurn: 2,
);

const toolbarCutSupply = ArmySupplyView(
  status: ArmySupplyStatusView.cut,
  source: null,
  distance: null,
  range: null,
  recoveryPerTurn: 1,
);

// Full-health unitActionOptions from the standard ruleset, before modifiers.
// Movement is in half-points. Attack support is independent of visible targets.
typedef _UnitProfile = ({int hp, int movement, bool attacks});

const _standardUnits = <VisibleUnitKind, _UnitProfile>{
  VisibleUnitKind.commander: (hp: 8, movement: 10, attacks: true),
  VisibleUnitKind.warrior: (hp: 10, movement: 6, attacks: true),
  VisibleUnitKind.archer: (hp: 7, movement: 6, attacks: true),
  VisibleUnitKind.settler: (hp: 1, movement: 6, attacks: false),
  VisibleUnitKind.worker: (hp: 1, movement: 6, attacks: false),
  VisibleUnitKind.merchant: (hp: 1, movement: 6, attacks: false),
  VisibleUnitKind.scout: (hp: 5, movement: 6, attacks: true),
  VisibleUnitKind.spearman: (hp: 10, movement: 6, attacks: true),
  VisibleUnitKind.cavalry: (hp: 10, movement: 10, attacks: true),
  VisibleUnitKind.catapult: (hp: 7, movement: 4, attacks: true),
  VisibleUnitKind.heavyInfantry: (hp: 13, movement: 6, attacks: true),
  VisibleUnitKind.fieldCannon: (hp: 8, movement: 4, attacks: true),
  VisibleUnitKind.rifleman: (hp: 11, movement: 6, attacks: true),
  VisibleUnitKind.tank: (hp: 16, movement: 10, attacks: true),
  VisibleUnitKind.scoutShip: (hp: 8, movement: 10, attacks: true),
  VisibleUnitKind.warship: (hp: 14, movement: 10, attacks: true),
  VisibleUnitKind.reconPlane: (hp: 6, movement: 14, attacks: true),
};

/// Real selection/query/command workflows, without an animated Flame viewport.
final class SelectionToolbarFixture {
  SelectionToolbarFixture(
    this.sample, {
    VisibleUnitKind? kind,
    this.activeOrder,
    this.queuedMove,
    this.canHeal,
    this.supply,
    this.isTurnSkipped = false,
    this.rejectedAction = UnitActionKindView.fortify,
    this.movementTargetingAvailable,
    this.hasKnownHealth = true,
    this.selectedHealth,
    this.attack,
    this.unitName,
    this.moveResult,
    this.workerJob,
    this.carriedArtifactId,
    this.artifacts = const [],
    this.additionalUnits = const [],
    this.withdrawal = false,
    this.fog,
    this.cityQueue,
    this.cityInspection,
    this.productionOverview,
  }) : kind =
           kind ??
           (sample == ToolbarSelectionSample.worker
               ? VisibleUnitKind.worker
               : VisibleUnitKind.warrior);

  final ToolbarSelectionSample sample;
  final VisibleUnitKind kind;
  final ActiveUnitOrderView? activeOrder;
  final QueuedUnitMoveView? queuedMove;
  final bool? canHeal;
  final ArmySupplyView? supply;
  final bool isTurnSkipped;
  final UnitActionKindView rejectedAction;
  final bool? movementTargetingAvailable;
  final bool hasKnownHealth;
  final (int, int)? selectedHealth;
  final UnitAttackOptionsView? attack;
  final String? unitName;
  final MoveUnitResultView? moveResult;
  final WorkerJobView? workerJob;
  final String? carriedArtifactId;
  final List<WorldArtifactView> artifacts;
  final List<VisibleUnitView> additionalUnits;
  final bool withdrawal;
  final MapFogView? fog;
  final CityProductionQueueView? cityQueue;
  final CityInspectionView? cityInspection;
  final ProductionOverviewFixture? productionOverview;

  // Direct users of this fixture and the archived dock keep the old sample.
  bool _live = false;
  _UnitProfile get _profile =>
      _live ? _standardUnits[kind]! : (hp: 10, movement: 12, attacks: false);

  bool get _wounded {
    if (canHeal case final explicit?) return explicit;
    if (selectedHealth case (final current, final max)) return current < max;
    return !_live || activeOrder?.kind == ActiveUnitOrderKindView.healing;
  }

  int get _movement {
    if (!_live) return _profile.movement;
    if (isTurnSkipped || queuedMove != null || activeOrder != null) return 0;
    return _profile.movement;
  }

  UnitAttackOptionsView _attack() {
    if (attack case final explicit?) return explicit;
    if (!_profile.attacks) return const UnitAttackOptionsView.unavailable();
    return UnitAttackOptionsView(
      supportsAttack: true,
      rejectionCode: _movement == 0
          ? CombatRejectionCodeView.attackerExhausted
          : null,
      targets: const [],
    );
  }

  late final VisibleUnitView unit = VisibleUnitView(
    id: 'toolbar-unit',
    ownerPlayerId: 'preview-player',
    kind: kind,
    canOfferCityFounding: kind == VisibleUnitKind.settler,
    name: unitName ?? (kind == VisibleUnitKind.worker ? 'Marcus' : 'Legio I'),
    coordinate: (col: 0, row: 0),
    movementUnits: _movement,
    queuedTarget: _live && queuedMove != null ? (col: 1, row: 0) : null,
    posture: switch (activeOrder?.kind) {
      ActiveUnitOrderKindView.healing ||
      ActiveUnitOrderKindView.fortification => VisibleUnitPosture.fortified,
      _ => VisibleUnitPosture.active,
    },
    hitPoints: hasKnownHealth ? _visibleHp : null,
    maximumHitPoints: hasKnownHealth ? _profile.hp : null,
    workerBuildCharges: kind == VisibleUnitKind.worker ? 3 : 0,
    workerJob: workerJob,
    carriedArtifactId: carriedArtifactId,
  );

  int get _visibleHp {
    if (!_live) return 8;
    if (_wounded && selectedHealth == null && _profile.hp > 2) {
      return _profile.hp - 2;
    }
    return _profile.hp;
  }

  late final CityView city = testCityView(
    name: 'Kraków',
    population: 6,
    productionQueue: cityQueue,
    visibleControlledHexes: const [(col: 1, row: 1), (col: 1, row: 0)],
  );

  late final MapScene scene = _scene();
  MapScene _scene() {
    var base = testMapScene(
      cols: 4,
      rows: 4,
      artifacts: artifacts,
      units: [if (_isUnit) unit, ...additionalUnits],
      cities: sample == ToolbarSelectionSample.city ? [city] : [],
    );
    if (withdrawal) base = base.withPlayer(promisedWithdrawal(base.player));
    return fog == null
        ? base
        : base.withPlayer(targetFeedbackPlayer(base.player, fog: fog));
  }

  late final FakeHexInspectionSession inspection = FakeHexInspectionSession(
    scene: scene,
  );
  late final FakeGameSession session = FakeGameSession.success(
    scene,
    reachableResult: testReachableView(
      unitId: unit.id,
      hasQueuedPath: queuedMove != null,
      availableMovementUnits: movementTargetingAvailable == false
          ? 0
          : _movement,
    ),
    routeResult: _route(),
    moveResult: moveResult,
    cityInspection: cityInspection ?? testCityInspectionView(),
    productionOverviewResult: productionOverview,
    workerOptionsResult: _workerOptions(),
    logisticsOptions: kind == VisibleUnitKind.scout ? _scoutOptions() : null,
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
      canHeal: _wounded,
      supply: supply,
      hitPoints: selectedHealth?.$1 ?? (_live ? unit.hitPoints : null),
      maximumHitPoints:
          selectedHealth?.$2 ?? (_live ? unit.maximumHitPoints : null),
      attack: _attack(),
      activeOrders: [?activeOrder],
      queuedMove: queuedMove,
      isTurnSkipped: isTurnSkipped,
      hasCancelableOrder:
          activeOrder != null || queuedMove != null || isTurnSkipped,
      movementUnits: _movement,
      maximumMovementUnits: _profile.movement,
      movementUnitsPerPoint: 2,
    ),
    workerResult: const WorkerCommandResultView.rejected(
      rejectionCode: WorkerRejectionCodeView.workerUnavailable,
    ),
  );

  late final MapPresentationController controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(
      session,
      hexInspection: inspection,
    ),
  );

  RoutePlanView? _route() {
    final base = testRoutePlanView(unitId: unit.id);
    if (!_live) return base;
    if (_movement < base.totalCostUnits) return null;
    return RoutePlanView(
      stamp: base.stamp,
      unitId: unit.id,
      target: base.target,
      destination: base.destination,
      totalCostUnits: base.totalCostUnits,
      availableMovementUnits: _movement,
      remainingMovementUnits: _movement - base.totalCostUnits,
      estimatedTurns: base.estimatedTurns,
      stepTurns: base.stepTurns,
      steps: base.steps,
      roadStepIndices: base.roadStepIndices,
    );
  }

  UnitLogisticsOptionsView _scoutOptions() => UnitLogisticsOptionsView(
    stamp: testSessionStamp(),
    unitId: unit.id,
    autoExplore: const AutoExploreOptionView(
      target: (col: 1, row: 0),
      totalCostUnits: 4,
    ),
    movementUnitsPerPoint: 2,
    merchantRouteAvailability: MerchantActionAvailabilityView.notMerchant,
    merchantTravelAvailability: MerchantActionAvailabilityView.notMerchant,
    merchantRouteDestinations: const [],
    merchantTravelDestinations: const [],
    detachments: const [],
  );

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
    _live = hasMenu;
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
