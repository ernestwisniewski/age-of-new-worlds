import 'dart:async';

import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

const armyTroops = [
  VisibleArmyTroopView(kind: 'warrior', count: 11),
  VisibleArmyTroopView(kind: 'archer', count: 3),
  VisibleArmyTroopView(kind: 'settler', count: 2),
];

final class ArmyToolbarFixture {
  ArmyToolbarFixture({
    List<VisibleArmyTroopView> troops = armyTroops,
    bool readOnly = false,
    bool exhausted = false,
    bool hasOrder = false,
    VisibleUnitKind kind = VisibleUnitKind.commander,
    List<LogisticsTroopKindView> legal = const [LogisticsTroopKindView.warrior],
  }) {
    unit = testVisibleUnit(
      id: 'army-unit',
      name: 'Marcus Aurelius',
      kind: kind,
      army: troops,
      movementUnits: exhausted ? 0 : 12,
      posture: hasOrder
          ? VisibleUnitPosture.fortified
          : VisibleUnitPosture.active,
    );
    scene = testMapScene(
      units: [
        unit,
        testVisibleUnit(
          id: 'other-unit',
          kind: VisibleUnitKind.warrior,
          coordinate: (col: 2, row: 0),
        ),
      ],
    );
    logistics = ArmyLogisticsSession(scene.player, legal);
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(unitId: unit.id),
      unitActionOptionsResult: testUnitActionOptions(
        unitId: unit.id,
        enabled: !exhausted,
        movementUnits: unit.movementUnits,
        hasCancelableOrder: hasOrder,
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
  late final ArmyLogisticsSession logistics;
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
        for (final kind in [
          VisibleUnitKind.commander,
          VisibleUnitKind.warrior,
          VisibleUnitKind.archer,
          VisibleUnitKind.settler,
        ])
          MapSpriteCatalog.idleUnitSequence(kind).frame(0),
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
                onPrimaryAction: () async {},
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
        key: const ValueKey('army-toolbar-golden'),
        child: navigation == null
            ? hud
            : MapGamepadNavigationScope(navigation: navigation, child: hud),
      ),
    );
    controller.selectUnit(unit.id);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    final button = find.byKey(const ValueKey('open-army'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }
}

final class ArmyLogisticsSession implements UnitLogisticsSessionPort {
  ArmyLogisticsSession(this.player, this.legal);

  PlayerMapView player;
  final List<LogisticsTroopKindView> legal;
  final commands = <({int revision, UnitLogisticsActionView action})>[];
  int queries = 0;
  Completer<UnitLogisticsCommandResultView>? commandReply;

  @override
  Future<UnitLogisticsOptionsView> unitLogisticsOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    queries += 1;
    return UnitLogisticsOptionsView(
      movementUnitsPerPoint: 2,
      merchantRouteAvailability: MerchantActionAvailabilityView.notMerchant,
      merchantTravelAvailability: MerchantActionAvailabilityView.notMerchant,
      stamp: player.stamp,
      unitId: unitId,
      autoExplore: null,
      merchantRouteDestinations: const [],
      merchantTravelDestinations: const [],
      detachments: [
        for (final kind in legal)
          DetachmentOptionView(troopKind: kind, destination: (col: 1, row: 0)),
      ],
    );
  }

  @override
  Future<UnitLogisticsCommandResultView> executeUnitLogistics({
    required int expectedRevision,
    required UnitLogisticsActionView action,
  }) {
    commands.add((revision: expectedRevision, action: action));
    return commandReply?.future ??
        Future.value(
          const UnitLogisticsCommandResultView.rejected(
            rejectionCode:
                UnitLogisticsRejectionCodeView.detachmentDestinationUnavailable,
          ),
        );
  }
}
