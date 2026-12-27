import 'package:aonw_flutter/features/empire/presentation/empire_overview_overlay.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../empire/empire_stability_fixture.dart';

const _unit = 'preview-commander';
const _center = (col: 1, row: 1);
final _target = find.byKey(const ValueKey(('empire-unit', _unit)));
final _overlay = find.byType(EmpireOverviewOverlay);

void main() {
  for (final city in [false, true]) {
    testWidgets(
      'enemy range focuses the exact stacked target without commands, city=$city',
      (tester) async {
        final h = await _Harness.mount(tester, exposed: true);
        await tester.tap(find.byKey(const ValueKey('open-empire')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey(('empire-priority', 'exposure'))),
        );
        await tester.pumpAndSettle();
        expect(h.ready.interaction.selected, isNull);
        expect(
          find.byKey(const ValueKey(('empire-unit', 'foreign'))),
          findsNothing,
        );
        final target = city
            ? find.byKey(const ValueKey(('empire-city', 'preview-city')))
            : _target;
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(h.ready.empireOverview, isNull);
        expect(h.ready.interaction.selected, _center);
        if (city) {
          expect(h.ready.interaction.city?.cityId, 'preview-city');
          expect(h.ready.interaction.production?.catalogOpen, isFalse);
        } else {
          expect(h.ready.interaction.selectedUnitId, _unit);
        }
        expect(h.session.unitActionCalls, 0);
        expect(h.session.cityCommandCalls, 0);
        expect(h.session.productionCommandCalls, 0);
        expect(h.session.endTurnCalls, 0);
      },
    );
  }
  for (final readOnly in [false, true]) {
    testWidgets(
      'Empire refocuses the exact stacked unit without new orders or queries, readOnly=$readOnly',
      (tester) async {
        final h = await _Harness.mount(tester, readOnly: readOnly);
        final camera = h.game.mapCamera;
        camera.centerOnHex((col: 7, row: 3));
        await h.chooseCommander(tester);
        final selection = h.ready.interaction;
        expect(selection.selectedUnitId, _unit);
        expect(selection.selected, _center);
        if (readOnly) expect(selection.moveTargeting, isFalse);
        final marker = h.game.world.unitLayer
            .componentForUnit(_unit)!
            .visualCenter;
        final position = (x: marker.dx, y: marker.dy);
        expect(camera.debugTransform!.worldCenter, position);
        final queries = [...h.session.selectionRequestOrder];
        final actions = h.session.unitActionOptionsCalls;
        expect(queries, contains('reachable'));

        camera.centerOnHex((col: 7, row: 3));
        expect(camera.debugTransform!.worldCenter, isNot(position));
        await h.chooseCommander(tester);
        expect(camera.debugTransform!.worldCenter, position);
        expect(h.ready.interaction, same(selection));
        expect(h.session.selectionRequestOrder, queries);
        expect(h.session.unitActionOptionsCalls, actions);
        expect(h.session.unitActionCalls, 0);
        expect(h.session.logisticsCommandCalls, 0);
        expect(h.session.endTurnCalls, 0);
      },
    );
  }

  testWidgets(
    'obsolete Empire callbacks and foreign units leave the panel open',
    (tester) async {
      final h = await _Harness.mount(tester);
      await h.openReady(tester);
      final stale = tester.widget<EmpireOverviewOverlay>(_overlay).onUnit;
      h.controller.inspectEmpire();
      await tester.pumpAndSettle();
      final current = h.ready.empireOverview;
      expect(current, isNotNull);
      stale(_unit);
      await tester.pumpAndSettle();
      expect(h.ready.empireOverview, same(current));
      tester.widget<EmpireOverviewOverlay>(_overlay).onUnit('foreign');
      await tester.pumpAndSettle();
      expect(h.ready.empireOverview, same(current));
      expect(find.byKey(const ValueKey('close-empire')), findsOneWidget);
      expect(h.ready.interaction.selectedUnitId, isNull);
      expect(h.ready.inspection, isNull);
      expect(h.session.selectionRequestOrder, isEmpty);
    },
  );
}

final class _Harness {
  _Harness(this.session, this.controller);
  final FakeGameSession session;
  final MapPresentationController controller;
  final game = AonwFlameGame();
  GameSessionReady get ready => controller.state as GameSessionReady;

  static Future<_Harness> mount(
    WidgetTester tester, {
    bool readOnly = false,
    bool exposed = false,
  }) async {
    final scene = testMapScene(
      cols: 10,
      rows: 6,
      diplomacy: exposed ? stabilityPlayer().diplomacy : null,
      cities: [testCityView(center: _center)],
      units: [
        testVisibleUnit(
          id: 'merchant',
          coordinate: _center,
          name: 'Merchant',
          kind: VisibleUnitKind.merchant,
        ),
        testVisibleUnit(id: _unit, coordinate: _center),
        testVisibleUnit(
          id: 'foreign',
          ownerPlayerId: 'other',
          coordinate: (col: 2, row: 1),
          threatenedHexes: exposed ? const [_center] : const [],
        ),
      ],
    );
    final session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(unitId: _unit),
      cityInspection: testCityInspectionView(),
    );
    final capabilities = testGameSessionCapabilities(session);
    final controller = MapPresentationController(
      capabilities: readOnly
          ? capabilities.forViewer(map: session)
          : capabilities,
    );
    addTearDown(controller.dispose);
    final h = _Harness(session, controller);
    const size = Size(390, 844);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LocalizedTestApp(
        home: MediaQuery(
          data: const MediaQueryData(size: size, disableAnimations: true),
          child: MapScreen(
            controller: controller,
            flameGameFactory: () => h.game,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return h;
  }

  Future<void> openReady(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('open-empire')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey(('empire-filter', 'readyUnits'))),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(_target);
    await tester.pumpAndSettle();
  }

  Future<void> chooseCommander(WidgetTester tester) async {
    await openReady(tester);
    await tester.tap(_target);
    await tester.pumpAndSettle();
    expect(ready.empireOverview, isNull);
    expect(find.byKey(const ValueKey('close-empire')), findsNothing);
  }
}
