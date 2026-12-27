import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_overlay.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../empire/empire_stability_fixture.dart';
import 'map_handoff_gamepad_fixture.dart';
import 'map_withdrawal_fixture.dart';

const _unit = 'preview-commander';
const _center = (col: 1, row: 1);
final _target = find.byKey(const ValueKey(('empire-unit', _unit)));
final _overlay = find.byType(EmpireOverviewOverlay);

void main() {
  testWidgets('a viewer can return on the last replay frame', (tester) async {
    final h = await _Harness.mount(tester, readOnly: true, terminal: true);
    await h.chooseCommander(tester);
    await h.chooseCommander(tester, returning: true);
    expect(h.session.unitActionCalls, 0);
    expect(h.session.endTurnCalls, 0);
  });

  testWidgets('a hot-seat handoff discards the previous empire view', (
    tester,
  ) async {
    final h = await HandoffGamepadHarness.mount(tester);
    await tester.tap(find.byKey(const ValueKey('open-empire')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey(('empire-filter', 'stability'))),
    );
    await tester.pumpAndSettle();
    final previous = tester.widget<EmpireOverviewOverlay>(_overlay);
    expect(previous.memory, isNotNull);
    await h.handoff(tester);
    expect(h.ready.localHandoff.blocksGameplay, isTrue);
    expect(tester.widget<EmpireOverviewOverlay>(_overlay).memory, isNull);
    h.controller.confirmLocalHandoff();
    await tester.pumpAndSettle();
    expect(h.ready.recipient.actorPlayerId, 'player-2');
    expect(tester.widget<EmpireOverviewOverlay>(_overlay).onReturn, isNull);
    await tester.tap(find.byKey(const ValueKey('open-empire')));
    await tester.pumpAndSettle();
    final next = tester.widget<EmpireOverviewOverlay>(_overlay);
    expect(next.memory, isNotNull);
    expect(next.memory, isNot(same(previous.memory)));
  });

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
      'withdrawal warning focuses a stacked unit and restores commitments, readOnly=$readOnly',
      (tester) async {
        final h = await _Harness.mount(
          tester,
          readOnly: readOnly,
          withdrawal: true,
        );
        final empire = find.byKey(const ValueKey('open-empire'));
        final warning = find.byKey(
          const ValueKey(('empire-priority', 'withdrawal')),
        );
        final filter = find.byKey(
          const ValueKey(('empire-filter', 'commitments')),
        );
        final scroll = find.descendant(
          of: find.byKey(const ValueKey('empire-overview-scroll')),
          matching: find.byType(Scrollable),
        );
        await tester.tap(empire);
        await tester.pumpAndSettle();
        await tester.ensureVisible(warning);
        await tester.pumpAndSettle();
        await tester.tap(warning);
        await tester.pumpAndSettle();
        expect(filter, findsOneWidget);
        expect(h.ready.interaction.selected, isNull);
        if (!readOnly) {
          await h.visitPromiseContact(tester, scroll);
          await tester.scrollUntilVisible(filter, -150, scrollable: scroll);
          await tester.pumpAndSettle();
          expect(filter.hitTestable(), findsOneWidget);
        }
        await tester.scrollUntilVisible(_target, 150, scrollable: scroll);
        await tester.pumpAndSettle();
        await tester.tap(_target);
        await tester.pumpAndSettle();
        expect(h.ready.empireOverview, isNull);
        expect(h.ready.interaction.selectedUnitId, _unit);
        expect(h.ready.interaction.selected, _center);
        expect(
          h.game.world.selectionLayer.debugWithdrawalTargets,
          readOnly ? isEmpty : equals({(col: 0, row: 1)}),
        );
        expect(find.byTooltip('Return to empire'), findsOneWidget);
        await tester.tap(empire);
        await tester.pumpAndSettle();
        expect(_target.hitTestable(), findsOneWidget);
        await tester.scrollUntilVisible(filter, -150, scrollable: scroll);
        await tester.pumpAndSettle();
        expect(filter.hitTestable(), findsOneWidget);
        expect(warning, findsNothing);
        expect(h.session.unitActionCalls, 0);
        expect(h.session.diplomacyCommandCalls, 0);
        expect(h.session.endTurnCalls, 0);
      },
    );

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
        await h.chooseCommander(tester, returning: true);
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

  testWidgets('another selection invalidates the return action', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await h.chooseCommander(tester);
    final stale = tester.widget<EmpireOverviewOverlay>(_overlay).onReturn!;
    h.controller.selectUnit('merchant');
    await tester.pumpAndSettle();
    expect(h.ready.interaction.selectedUnitId, 'merchant');
    expect(tester.widget<EmpireOverviewOverlay>(_overlay).onReturn, isNull);
    stale();
    await tester.pumpAndSettle();
    expect(h.ready.empireOverview, isNull);
    await h.openReady(tester);
    expect(_target.hitTestable(), findsOneWidget);
  });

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
    bool terminal = false,
    bool exposed = false,
    bool withdrawal = false,
  }) async {
    final base = testMapScene(
      cols: 10,
      rows: 6,
      outcome: terminal
          ? GameOutcomeView(
              condition: GameOutcomeConditionView.conquest,
              winnerPlayerId: 'preview-player',
              scoreByPlayerId: const {},
            )
          : null,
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
    final scene = withdrawal
        ? base.withPlayer(promisedWithdrawal(base.player))
        : base;
    final session = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(unitId: _unit, tiles: withdrawalTiles),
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

  Future<void> visitPromiseContact(WidgetTester tester, Finder scroll) async {
    final partner = find.byKey(const ValueKey(('empire-contact', 'other')));
    await tester.scrollUntilVisible(partner, 150, scrollable: scroll);
    await tester.pumpAndSettle();
    await tester.tap(partner);
    await tester.pumpAndSettle();
    expect(ready.empireOverview, isNull);
    final panel = tester.widget<DiplomacyPanel>(find.byType(DiplomacyPanel));
    expect(panel.initialTargetPlayerId, 'other');
    expect(panel.initialTruce, isFalse);
    expect(panel.initialTrade, isFalse);
    expect(session.historyRequests.map((request) => request.$2), ['other']);
    await tester.tap(find.byKey(const ValueKey('return-to-empire')));
    await tester.pumpAndSettle();
    expect(find.byType(DiplomacyPanel), findsNothing);
    expect(partner.hitTestable(), findsOneWidget);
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

  Future<void> chooseCommander(
    WidgetTester tester, {
    bool returning = false,
  }) async {
    if (returning) {
      expect(find.byTooltip('Return to empire'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-empire')));
      await tester.pumpAndSettle();
      expect(_target.hitTestable(), findsOneWidget);
    } else {
      await openReady(tester);
    }
    await tester.tap(_target);
    await tester.pumpAndSettle();
    expect(ready.empireOverview, isNull);
    expect(find.byKey(const ValueKey('close-empire')), findsNothing);
  }
}
