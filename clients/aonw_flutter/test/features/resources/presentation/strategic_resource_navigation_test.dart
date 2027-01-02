import 'package:aonw_flutter/features/diplomacy/application/diplomacy_session_port.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/resource_trade_offers_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/hex_inspection_test_fixture.dart';
import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import 'resource_test_fixture.dart';
import 'strategic_resource_fixture.dart';

part 'fuel_damage_cases.dart';

void main() {
  _fuelDamageCases();
  testWidgets('a fuel alert inspects only the idle deposit with no orders', (
    tester,
  ) async {
    final inspection = FakeHexInspectionSession(
      scene: testMapScene(cols: 7, rows: 7),
    );
    final (controller, session) = await _mount(
      tester,
      player: _fuelPlayer(),
      inspection: inspection,
    );
    final target = find.byKey(const ValueKey('fuel-inspectOil'));
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(inspection.requests, [(revision: 0, coordinate: _oilHex)]);
    expect((controller.state as GameSessionReady).interaction.selected, isNull);
    expect(session.cityCommandCalls, 0);
    expect(session.workerCommandCalls, 0);
    expect(session.diplomacyCommandCalls, 0);
    expect(
      find.byKey(const ValueKey('resource-details-resources')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('fog and war do not expose shortcuts from a fuel alert', (
    tester,
  ) async {
    final (_, session) = await _mount(
      tester,
      player: _fuelPlayer(hidden: true, atWar: true),
    );
    expect(find.textContaining('Tank fuel shortfall'), findsOneWidget);
    expect(find.byKey(const ValueKey('fuel-inspectOil')), findsNothing);
    expect(find.byKey(const ValueKey('fuel-importOil')), findsNothing);
    expect(session.tradeOffersRequests, isEmpty);
  });

  testWidgets('stale shortcuts cannot reopen a closed alert', (tester) async {
    final inspection = FakeHexInspectionSession(
      scene: testMapScene(cols: 7, rows: 7),
    );
    final (_, session) = await _mount(
      tester,
      player: _fuelPlayer(),
      inspection: inspection,
    );
    final actions = [
      for (final name in ['inspectOil', 'importOil'])
        tester
            .widget<OutlinedButton>(find.byKey(ValueKey('fuel-$name')))
            .onPressed!,
    ];
    await tester.tap(find.byKey(const ValueKey('close-resource-details')));
    await tester.pumpAndSettle();
    for (final action in actions) {
      action();
    }
    await tester.pumpAndSettle();
    expect(inspection.requests, isEmpty);
    expect(session.tradeOffersRequests, isEmpty);
    expect(find.byType(DiplomacyPanel), findsNothing);
  });

  testWidgets('a current penalty opens an oil offer without submitting it', (
    tester,
  ) async {
    final (_, session) = await _mount(
      tester,
      player: _fuelPlayer(penaltyOnly: true),
      offers: const [MapResource.marble, MapResource.oil],
    );
    expect(find.textContaining('Tank fuel shortfall'), findsNothing);
    final link = find.byKey(const ValueKey('fuel-importOil'));
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(session.tradeOffersRequests, [(0, 'partner')]);
    expect(session.diplomacyCommandCalls, 0);
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    final panel = tester.widget<DiplomacyPanel>(find.byType(DiplomacyPanel));
    expect(panel.initialPurchase, MapResource.oil);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(session.diplomacyCommandCalls, 1);
    final action = session.lastDiplomacyAction as OpenResourceTradeActionView;
    expect(action.resource, MapResource.oil);
    expect(action.targetPlayerId, 'partner');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a contact without oil never silently offers another resource', (
    tester,
  ) async {
    final (_, session) = await _mount(tester, player: _fuelPlayer());
    final link = find.byKey(const ValueKey('fuel-importOil'));
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('trade-purchase-unavailable')),
      findsOneWidget,
    );
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(session.diplomacyCommandCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('inventory selects the referenced city in the shared map', (
    tester,
  ) async {
    final (controller, session) = await _mount(tester);
    final city = find.descendant(
      of: find.byKey(const ValueKey('resource-allocation-warsaw')),
      matching: find.byType(OutlinedButton),
    );
    await tester.ensureVisible(city);
    await tester.tap(city);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('resource-details-resources')),
      findsNothing,
    );
    final ready = controller.state as GameSessionReady;
    expect(ready.interaction.selected, (col: 1, row: 1));
    expect(session.cityInspectionCalls, 1);
    expect(session.productionOverviewCalls, 1);
    expect(session.cityCommandCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Open trade preselects the partner and a resource trade', (
    tester,
  ) async {
    final (_, session) = await _mount(tester);
    final trade = find.descendant(
      of: find.byKey(const ValueKey('resource-partner-partner')),
      matching: find.byType(OutlinedButton),
    );
    await tester.ensureVisible(trade);
    await tester.tap(trade);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('resource-details-resources')),
      findsNothing,
    );
    final panel = tester.widget<DiplomacyPanel>(find.byType(DiplomacyPanel));
    expect(panel.initialTargetPlayerId, 'partner');
    expect(panel.initialTrade, isTrue);
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    expect(submit.hitTestable(), findsOneWidget);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(session.diplomacyCommandCalls, 1);
    final action = session.lastDiplomacyAction as OpenResourceTradeActionView;
    expect(action.targetPlayerId, 'partner');
    expect(action.resource, MapResource.marble);
    expect(session.tradeOffersRequests, [
      (session.scene!.player.stamp.revision, 'partner'),
    ]);
    expect(tester.takeException(), isNull);
  });
}

Future<(MapPresentationController, FakeGameSession)> _mount(
  WidgetTester tester, {
  PlayerMapView? player,
  FakeHexInspectionSession? inspection,
  List<MapResource> offers = const [MapResource.marble],
}) async {
  tester.view.physicalSize = const Size(1024, 768);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final scene = testMapScene(
    cols: 7,
    rows: 7,
  ).withPlayer(player ?? strategicResourcePlayer());
  final session = FakeGameSession.success(
    scene,
    cityInspection: testCityInspectionView(cityId: 'warsaw'),
    diplomacyResult: const DiplomacyCommandResultView.rejected(
      rejectionCode: DiplomacyRejectionCodeView.resourceTradeExportUnavailable,
    ),
  );
  session.tradeOffersHandler = (revision, target) async =>
      ResourceTradeOffersView(
        stamp: scene.player.stamp,
        counterpartPlayerId: target,
        blockedByWar: false,
        maximumGoldPerTurn: 19,
        purchases: offers,
        exchanges: [],
      );
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(
      session,
      hexInspection: inspection,
    ),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MapScreen(controller: controller, onOpenSettings: () {}),
    ),
  );
  await tester.pumpAndSettle();
  final resources = find.byKey(const ValueKey('resource-resources'));
  await tester.ensureVisible(resources);
  await tester.tap(resources);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('open-strategic-economy')));
  await tester.pumpAndSettle();
  expect(session.cityCommandCalls, 0);
  expect(session.diplomacyCommandCalls, 0);
  return (controller, session);
}

const _oilHex = (col: 2, row: 1);

PlayerMapView _fuelPlayer({
  bool atWar = false,
  bool hidden = false,
  bool penaltyOnly = false,
  FieldImprovementView? site,
}) {
  final base = strategicResourcePlayer();
  return resourcePlayerFixture(
    participants: base.participants,
    fields: [?site],
    fog: hidden
        ? MapFogView(
            enabled: true,
            discoveredHexes: const [_oilHex],
            visibleHexes: const [(col: 1, row: 1)],
          )
        : null,
    cities: [
      testCityView(
        id: 'warsaw',
        visibleControlledHexes: const [
          (col: 1, row: 1),
          (col: 1, row: 0),
          _oilHex,
        ],
      ),
    ],
    diplomacy: DiplomacyView(
      relations: [
        DiplomaticRelationView(
          counterpartPlayerId: 'partner',
          status: atWar
              ? DiplomaticRelationStatusView.war
              : DiplomaticRelationStatusView.friendly,
          relationScore: 0,
          statusExpiresOnTurn: null,
          lastChangedTurn: null,
          lastChangeReason: null,
        ),
      ],
      proposals: const [],
      messages: const [],
      resourceTradeAgreements: const [],
    ),
    inventory: PlayerStrategicResourceInventoryView(
      availableTypeCount: 0,
      shortageTypeCount: 0,
      attentionCount: 1,
      balances: [
        for (final row in PlayerStrategicResourceInventoryView.empty().balances)
          if (row.resource != MapResource.oil)
            row
          else
            _oilBalance(penaltyOnly),
      ],
      allocations: const [],
      deposits: [
        ...base.economy.strategicResourceInventory.deposits.where(
          (entry) => entry.resource == MapResource.oil,
        ),
        PlayerStrategicResourceDepositView(
          cityId: 'warsaw',
          coordinate: _oilHex,
          resource: MapResource.oil,
          improvement: site?.improvement,
          amountPerTurn: null,
        ),
      ],
      expiringTradeIds: const [],
    ),
  );
}

PlayerStrategicResourceBalanceView _oilBalance(bool penaltyOnly) =>
    PlayerStrategicResourceBalanceView(
      resource: MapResource.oil,
      stockpiled: true,
      controlledDeposits: 2,
      available: 0,
      allocated: 0,
      storedTotal: 0,
      domesticProduction: 2,
      imports: 0,
      exports: 0,
      netPerTurn: penaltyOnly ? 0 : -1,
      sourceCount: 1,
      shortage: false,
      noFreeStock: false,
      unitUpkeep: StrategicResourceUpkeepView(
        perTurn: penaltyOnly ? 2 : 3,
        shortfall: penaltyOnly ? 0 : 1,
        turnsCovered: penaltyOnly ? null : 0,
        movementPenaltyUnits: penaltyOnly ? 2 : 0,
      ),
    );
