import 'dart:async';

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

enum MerchantFixtureOrder { none, route, travel, fortified }

const merchantCityNames = [
  'Aleksandria nad Wielką Rzeką',
  'Bizancjum u Złotego Rogu',
  'Carthago Nova nad morzem',
  'Damaszek przy Jedwabnym Szlaku',
  'Efez i Świątynia Artemidy',
  'Florencja w Dolinie Arno',
  'Genua nad Morzem Liguryjskim',
  'Halikarnas i Mauzoleum',
  'Ilion na wzgórzu Hisarlık',
  'Jerozolima na wzgórzach',
  'Konstantynopol przy Bosforze',
  'Leptis Magna na wybrzeżu',
  'Mediolan w Lombardii',
  'Neapol u stóp Wezuwiusza',
  'Ostia przy ujściu Tybru',
  'Palmyra na pustynnym szlaku',
  'Rzym nad brzegami Tybru',
  'Saloniki przy Via Egnatia',
  'Tyr na fenickim wybrzeżu',
  'Żelazny Gród u Bram Północy',
];

ValueKey<(String, String, Object)> merchantDestinationKey(
  MerchantSelectionMode mode,
  String cityId,
) => ValueKey((
  'unit-logistics',
  mode == MerchantSelectionMode.tradeRoute ? 'merchantRoute' : 'merchantTravel',
  cityId,
));

final class MerchantToolbarFixture {
  MerchantToolbarFixture({
    bool readOnly = false,
    int cityCount = 20,
    MerchantFixtureOrder order = MerchantFixtureOrder.none,
    MerchantActionAvailabilityView availability =
        MerchantActionAvailabilityView.available,
    List<String>? names,
    int? savedTravelFutureTurns,
  }) {
    unit = VisibleUnitView(
      id: 'merchant-unit',
      ownerPlayerId: 'preview-player',
      kind: VisibleUnitKind.merchant,
      name: 'Kupiec z Konstantynopola',
      coordinate: (col: 0, row: 0),
      movementUnits: 0,
      posture: order == MerchantFixtureOrder.fortified
          ? VisibleUnitPosture.fortified
          : VisibleUnitPosture.active,
      merchantRouteDestinationCityId: order == MerchantFixtureOrder.route
          ? 'city-0'
          : null,
      queuedTarget: order == MerchantFixtureOrder.travel
          ? (col: 1, row: 0)
          : null,
    );
    scene = testMapScene(
      cols: 7,
      rows: 7,
      units: [
        unit,
        testVisibleUnit(
          id: 'other-unit',
          kind: VisibleUnitKind.warrior,
          coordinate: (col: 1, row: 0),
        ),
      ],
      cities: [
        for (var index = 0; index < cityCount; index++)
          testCityView(
            id: 'city-$index',
            name: names?[index] ?? merchantCityNames[index],
            center: (col: index % 6 + 1, row: index ~/ 6),
          ),
      ],
    );
    logistics = MerchantToolbarLogistics(
      scene.player,
      availability: availability,
      routeActive: order == MerchantFixtureOrder.route,
    );
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(
        unitId: unit.id,
        hasQueuedPath: false,
        availableMovementUnits: 0,
        tiles: const [],
      ),
      unitActionOptionsResult: testUnitActionOptions(
        unitId: unit.id,
        hasCancelableOrder: order != MerchantFixtureOrder.none,
        activeOrder: order == MerchantFixtureOrder.fortified
            ? const ActiveUnitOrderView(
                kind: ActiveUnitOrderKindView.fortification,
                cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
                cancellationRejectionCode: null,
              )
            : null,
        queuedMove: order == MerchantFixtureOrder.travel
            ? QueuedUnitMoveView(futureTurns: savedTravelFutureTurns)
            : null,
        movementUnits: 0,
      ),
      unitActionResult: const UnitActionResultView.rejected(
        action: UnitActionKindView.cancel,
        unitId: 'merchant-unit',
        code: UnitActionRejectionCodeView.unitBusy,
      ),
    );
    final capabilities = testGameSessionCapabilities(
      session,
      logistics: logistics,
    );
    controller = MapPresentationController(
      capabilities: readOnly
          ? capabilities.forViewer(map: session)
          : capabilities,
    );
  }

  late final VisibleUnitView unit;
  late final MapScene scene;
  late final FakeGameSession session;
  late final MerchantToolbarLogistics logistics;
  late final MapPresentationController controller;
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    bool hasMenu = false,
    MapGamepadNavigation? navigation,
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
        MapSpriteCatalog.idleUnitSequence(unit.kind).frame(0),
      ]),
    );
    await controller.load();
    final app = LocalizedTestApp(
      locale: const Locale('pl'),
      theme: AonwTheme.dark,
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => TurnPresentationOverlays(
                turn: ready.recipient.turnView,
                turnMode: ready.recipient.turnMode,
                action: ready.turnAction,
                localAiTurn: ready.localAiTurn,
                onPrimaryAction: () => controller.navigateTurnActions(
                  step: 1,
                  endWhenEmpty: true,
                  inputAvailable: () => true,
                  onFocus: focused.add,
                ),
                hasPrimaryManualDecision: controller.hasPrimaryManualDecision,
                primaryManualDecisionTooltip: _primaryTooltip(context),
                pendingWork: ready.turnAction.pendingWork.view,
                workLoading: ready.turnAction.pendingWork.loading,
                recipient: ready.recipient,
                selection: MapSelectionOverlay(
                  scene: ready.scene,
                  interaction: ready.interaction,
                  controller: controller,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final hud = hasMenu
        ? AonwHudFrame(hasMenu: true, hasGuide: false, child: app)
        : app;
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('merchant-toolbar-golden'),
        child: navigation == null
            ? hud
            : MapGamepadNavigationScope(navigation: navigation, child: hud),
      ),
    );
    controller.selectUnit(unit.id);
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, [
    MerchantSelectionMode mode = MerchantSelectionMode.tradeRoute,
  ]) async {
    final button = find.byKey(ValueKey(('merchant-mode', mode.name)));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  final focused = <MapHexCoordinate>[];

  String? _primaryTooltip(BuildContext context) {
    final mode = ready.interaction.unitLogistics?.merchantSelection?.mode;
    if (mode == null) return null;
    return context.aonwL10n.merchantText(
      mode == MerchantSelectionMode.tradeRoute
          ? 'routeInstruction'
          : 'travelInstruction',
    );
  }
}

final class MerchantToolbarLogistics implements UnitLogisticsSessionPort {
  MerchantToolbarLogistics(
    this.player, {
    required this.availability,
    required this.routeActive,
  });

  PlayerMapView player;
  final MerchantActionAvailabilityView availability;
  final bool routeActive;
  final commands = <({int revision, UnitLogisticsActionView action})>[];
  final repeatedOptions = <String, UnitLogisticsOptionsView>{};
  Completer<UnitLogisticsCommandResultView>? commandReply;
  int queries = 0;

  @override
  Future<UnitLogisticsOptionsView> unitLogisticsOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    queries += 1;
    final repeated = repeatedOptions[unitId];
    if (repeated != null) return repeated;
    return UnitLogisticsOptionsView(
      stamp: player.stamp,
      unitId: unitId,
      movementUnitsPerPoint: 3,
      merchantRouteAvailability: availability,
      merchantTravelAvailability: routeActive
          ? MerchantActionAvailabilityView.routeConflict
          : availability,
      autoExplore: null,
      merchantRouteDestinations: _destinations(cost: 9, eta: 7),
      merchantTravelDestinations: _destinations(cost: 15, eta: 4),
      detachments: const [],
    );
  }

  List<MerchantDestinationOptionView> _destinations({
    required int cost,
    required int eta,
  }) => [
    for (final city in player.cities)
      MerchantDestinationOptionView(
        cityId: city.id,
        totalCostUnits: cost,
        estimatedTurns: eta,
      ),
  ];

  @override
  Future<UnitLogisticsCommandResultView> executeUnitLogistics({
    required int expectedRevision,
    required UnitLogisticsActionView action,
  }) {
    commands.add((revision: expectedRevision, action: action));
    return commandReply?.future ??
        Future.value(
          const UnitLogisticsCommandResultView.rejected(
            rejectionCode: UnitLogisticsRejectionCodeView.merchantRouteNotFound,
          ),
        );
  }
}
