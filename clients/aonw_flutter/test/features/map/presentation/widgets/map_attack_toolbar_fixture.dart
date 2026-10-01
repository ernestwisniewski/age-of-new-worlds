import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/attack_test_fixture.dart';
import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

final class AttackToolbarFixture {
  AttackToolbarFixture({
    bool city = false,
    bool supportsAttack = true,
    bool canStart = true,
    VisibleUnitKind unitKind = VisibleUnitKind.commander,
    CombatRejectionCodeView? rejection,
    bool empty = false,
    bool hasCancelableOrder = false,
    ActiveUnitOrderView? activeOrder,
    GameSessionCapabilities Function(FakeGameSession)? buildCapabilities,
  }) {
    final kind = city ? CombatTargetKindView.city : CombatTargetKindView.unit;
    final targetId = city ? 'defender-city' : 'defender';
    scene = testMapScene(
      units: [
        testVisibleUnit(
          kind: unitKind,
          hitPoints: 10,
          maximumHitPoints: 10,
          posture: activeOrder?.kind == ActiveUnitOrderKindView.fortification
              ? VisibleUnitPosture.fortified
              : VisibleUnitPosture.active,
        ),
        if (!city)
          testVisibleUnit(
            id: 'defender',
            ownerPlayerId: 'enemy',
            coordinate: (col: 1, row: 0),
          ),
      ],
      cities: [
        if (city)
          testCityView(
            id: targetId,
            ownerPlayerId: 'enemy',
            center: (col: 1, row: 0),
            owned: false,
          ),
      ],
    );
    session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(),
      unitActionOptionsResult: attackTestOptions(
        supportsAttack: supportsAttack,
        canStart: canStart,
        rejection: rejection,
        hasCancelableOrder: hasCancelableOrder,
        activeOrder: activeOrder,
        targets: empty || !canStart
            ? []
            : [attackTestTarget(kind: kind, id: targetId)],
      ),
      combatPreviewResult: attackTestPreview(kind: kind, targetId: targetId),
      combatResult: const CombatCommandResultView.rejected(
        rejectionCode: CombatRejectionCodeView.attackTargetOutOfRange,
      ),
    );
    controller = MapPresentationController(
      capabilities:
          buildCapabilities?.call(session) ??
          testGameSessionCapabilities(session),
    );
  }

  late final MapScene scene;
  late final FakeGameSession session;
  late final MapPresentationController controller;
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    Locale locale = const Locale('pl'),
    MapGamepadNavigation? navigation,
    MapScene Function(MapScene scene)? projectScene,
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
        MapSpriteCatalog.idleUnitSequence(
          scene.player.units.first.kind,
        ).frame(0),
      ]),
    );
    await controller.load();
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('attack-toolbar-golden'),
        child: _withNavigation(
          LocalizedTestApp(
            locale: locale,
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
                        scene: projectScene?.call(ready.scene) ?? ready.scene,
                        interaction: ready.interaction,
                        controller: controller,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          navigation,
        ),
      ),
    );
    controller.selectUnit('preview-commander');
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester) async {
    final button = find.byKey(const ValueKey('unit-attack-targeting'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Widget _withNavigation(Widget child, MapGamepadNavigation? navigation) =>
      navigation == null
      ? child
      : MapGamepadNavigationScope(navigation: navigation, child: child);

  Future<void> preview(WidgetTester tester) async {
    await start(tester);
    controller.select((col: 1, row: 0));
    await tester.pumpAndSettle();
  }
}
