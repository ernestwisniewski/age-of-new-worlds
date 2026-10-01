import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../application/map_active_order_cancellation_fixture.dart';
import '../../application/map_unit_action_intent_fixture.dart';

final class ActiveOrderCallbackFixture {
  ActiveOrderCallbackFixture(ActiveUnitOrderCancelCommandView command)
    : harness = ActiveOrderCancellationFixture(
        command: command,
        genericCancel: command == ActiveUnitOrderCancelCommandView.unitCancel,
      ) {
    controller = MapPresentationController.fromCoordinator(
      harness.harness.controller,
    );
  }

  final ActiveOrderCancellationFixture harness;
  late final MapPresentationController controller;

  Future<void> pump(WidgetTester tester) async {
    addTearDown(controller.dispose);
    final frames = SpriteFrames.createScope();
    addTearDown(frames.dispose);
    await tester.runAsync(
      () => frames.preload([
        MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.commander).frame(0),
      ]),
    );
    await controller.load();
    await tester.pumpWidget(
      LocalizedTestApp(
        theme: AonwTheme.dark,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final state = harness.ready;
              return TurnPresentationOverlays(
                turn: state.recipient.turnView,
                turnMode: state.recipient.turnMode,
                action: state.turnAction,
                localAiTurn: state.localAiTurn,
                onPrimaryAction: () async {},
                selection: MapSelectionOverlay(
                  scene: state.scene,
                  interaction: state.interaction,
                  controller: controller,
                ),
              );
            },
          ),
        ),
      ),
    );
    controller.selectUnit(intentUnitA);
    await tester.pumpAndSettle();
  }

  Future<void> changeWithoutRebuild(WidgetTester tester, String journey) =>
      tester.runAsync(() async {
        if (journey == 'reload') {
          await harness.harness.load();
        } else {
          await harness.harness.select(intentUnitB);
          if (journey == 'A-B-A') await harness.harness.select();
        }
      });

  Future<void> finish(WidgetTester tester) async {
    harness.completeRejected();
    await tester.pumpAndSettle();
  }
}
