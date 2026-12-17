import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_overlay.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import 'production_catalog_fixture.dart';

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

  for (final layout in [
    (size: const Size(390, 844), scale: 1.0),
    (size: const Size(667, 375), scale: 1.0),
    (size: const Size(667, 375), scale: 2.0),
    (size: const Size(390, 844), scale: 2.0),
    (size: const Size(1440, 900), scale: 2.0),
  ]) {
    testWidgets('production catalog keeps turn command accessible at $layout', (
      tester,
    ) async {
      tester.view.physicalSize = layout.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var activations = 0;
      final actions = <ProductionActionView>[];
      await tester.pumpWidget(
        _screen(
          layout.size,
          layout.scale,
          onCommand: () => activations++,
          onAction: actions.add,
        ),
      );
      await tester.pumpAndSettle();
      final command = find.byKey(const ValueKey('end-turn'));
      final panel = find.byKey(const ValueKey('production-modal'));
      final compact =
          layout.size.height < 520 && layout.size.width > layout.size.height;
      expect(command.hitTestable(), findsOneWidget);
      expect(tester.getSize(command).height, greaterThanOrEqualTo(48));
      expect(
        tester.getSize(command).width,
        closeTo((compact ? 96 : 136) * layout.scale, 0.01),
      );
      expect(
        tester.getRect(panel).bottom,
        lessThanOrEqualTo(tester.getRect(command).top),
      );
      await tester.tap(command);
      await tester.pumpAndSettle();
      expect(activations, 1);
      final choice = find.byKey(
        const ValueKey((
          'production-choice',
          StartBuildingActionView,
          'granary',
        )),
      );
      final produce = find.descendant(
        of: choice,
        matching: find.byType(FilledButton),
      );
      final catalog = find.byKey(const ValueKey('production-catalog-scroll'));
      await tester.scrollUntilVisible(
        produce,
        80,
        scrollable: find
            .descendant(of: catalog, matching: find.byType(Scrollable))
            .first,
        maxScrolls: 40,
      );
      await tester.pumpAndSettle();
      expect(produce.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(produce).intersect(tester.getRect(catalog)).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(produce);
      await tester.pumpAndSettle();
      expect(actions, hasLength(1));
      expect(actions.single, isA<StartBuildingActionView>());
      expect((actions.single as StartBuildingActionView).building, 'granary');
      expect(command.hitTestable(), findsOneWidget);
      expect(
        tester.getRect(panel).bottom,
        lessThanOrEqualTo(tester.getRect(command).top),
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _screen(
  Size size,
  double scale, {
  required VoidCallback onCommand,
  required ValueChanged<ProductionActionView> onAction,
}) {
  final recipient = PlayerMapView.preview(
    actorPlayerId: 'preview-player',
    stamp: testSessionStamp(),
    turn: 8,
    pendingAction: null,
    units: const [],
  );
  final work = PendingTurnActionsView(
    stamp: recipient.stamp,
    actorPlayerId: recipient.actorPlayerId,
    canActivate: true,
    actions: const [
      PendingCityProductionTurnActionView(
        cityId: 'preview-city',
        coordinate: (col: 1, row: 1),
      ),
    ],
  );
  return LocalizedTestApp(
    locale: const Locale('pl'),
    theme: AonwTheme.dark,
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(scale),
        disableAnimations: true,
      ),
      child: Scaffold(
        body: ProductionOverlay(
          inventory: PlayerStrategicResourceInventoryView.empty(),
          state: ProductionState(
            cityId: 'preview-city',
            catalogOpen: true,
            options: catalogOptions(),
          ),
          cityName: 'Kraków',
          treasury: 200,
          enabled: true,
          onAction: onAction,
          onInspect: (_) {},
          onClose: () {},
          turnCommand: TurnPresentationOverlays(
            turn: recipient.turnView,
            turnMode: recipient.turnMode,
            action: const TurnActionState(),
            onPrimaryAction: () async => onCommand(),
            localAiTurn: const LocalAiTurnState.idle(),
            recipient: recipient,
            pendingWork: work,
          ),
        ),
      ),
    ),
  );
}
