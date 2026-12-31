part of 'map_screen_supply_test.dart';

const _unit = (col: 9, row: 7);
const _delivery = (col: 10, row: 7);
const _city = (col: 11, row: 7);
const _safe = (col: 9, row: 8);
const _gate = (col: 11, row: 6);
const _other = (col: 14, row: 7);
const _report = ValueKey('map-supply-report');
const _openReport = ValueKey('open-supply-disruptions');

void _disruptionTests() {
  testWidgets('a threatened road still delivers and can be located', (
    tester,
  ) async {
    final scene = testMapScene();
    Object? located;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MapSupplyDisruptions(
            map: ArmySupplyMapView(
              city: const {},
              road: const {(col: 1, row: 0)},
              path: const [],
              blockades: const {},
              threatened: const {(col: 1, row: 0)},
            ),
            status: ArmySupplyStatusView.road,
            player: scene.player,
            symbols: const SizedBox.shrink(),
            onRecover: null,
            onLocate: (hex, unit) => located = (hex, unit),
          ),
        ),
      ),
    );
    expect(find.text('Threatened roads'), findsOneWidget);
    await tester.tap(find.byKey(_openReport));
    await tester.pumpAndSettle();
    expect(find.text('Road supply'), findsOneWidget);
    expect(find.textContaining('still deliver supplies'), findsOneWidget);
    expect(find.byKey(const ValueKey('supply-report-recovery')), findsNothing);
    await tester.tap(find.text('Threat · (1, 0)'));
    await tester.pumpAndSettle();
    expect(located, ((col: 1, row: 0), null));
  });

  for (final (size, scale, locale) in const [
    (Size(320, 640), 2.0, 'pl'),
    (Size(1280, 800), 1.0, 'en'),
    (Size(740, 360), 1.0, 'de'),
  ]) {
    testWidgets(
      'inspect a cut dispatch road without ordering a move at $size',
      (tester) async {
        final (game, controller, session) = await _openDisruptions(
          tester,
          size,
          scale,
          locale,
        );
        final gate = find.byKey(
          const ValueKey(('supply-location', Icons.cancel, _gate)),
        );
        await tester.scrollUntilVisible(
          gate,
          100,
          scrollable: find
              .descendant(
                of: find.byKey(_report),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(gate);
        await tester.pumpAndSettle();
        if (locale == 'pl') {
          expect(
            find.text('Droga wyjazdowa z miasta · (11, 6)'),
            findsOneWidget,
          );
        }
        game.mapCamera.centerOnHex(_other);
        final before = game.mapCamera.screenForHex(_gate)!;
        await tester.tap(gate);
        await tester.pumpAndSettle();
        expect(find.byKey(_report), findsNothing);
        expect(find.byKey(_openReport), findsOneWidget);
        expect(game.mapCamera.screenForHex(_gate), isNot(before));
        expect(game.world.supplyLayer.isVisible, isTrue);
        expect(game.world.supplyLayer.debugSymbols, contains('pathBlockade'));
        expect(controller.canConfirmMove, isFalse);
        expect(session.unitActionCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('switch to a cut-off unit and request its own actions', (
    tester,
  ) async {
    final (game, controller, session) = await _openDisruptions(
      tester,
      const Size(1100, 780),
      1,
      'en',
    );
    expect(find.text('Cut-off units · 2'), findsOneWidget);
    final unit = find.byKey(const ValueKey(('supply-unit', 'archers')));
    await tester.ensureVisible(unit);
    await tester.pumpAndSettle();
    session.reachableResult = testReachableView(
      unitId: 'archers',
      tiles: const [],
    );
    session.unitActionOptionsResult = _cutSession(
      archers: true,
    ).unitActionOptionsResult;
    await tester.tap(unit);
    await tester.pumpAndSettle();
    expect(find.byKey(_report), findsNothing);
    expect(session.lastUnitActionOptionsUnitId, 'archers');
    expect(game.world.debugScene?.interaction.selectedUnitId, 'archers');
    expect(game.world.supplyLayer.isVisible, isTrue);
    expect(game.world.supplyLayer.debugSymbols, isNot(contains('heal')));
    expect(find.byKey(_openReport), findsOneWidget);
    expect(controller.canConfirmMove, isFalse);
    expect(session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a changed selection removes the open private report', (
    tester,
  ) async {
    final (game, controller, session) = await _openDisruptions(
      tester,
      const Size(1100, 780),
      1,
      'en',
    );
    controller.select(null);
    await tester.pumpAndSettle();
    expect(game.world.supplyLayer.isVisible, isFalse);
    expect(find.byKey(_report), findsNothing);
    expect(find.byKey(_openReport), findsNothing);
    expect(find.byType(MapScreen), findsOneWidget);
    expect(session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'recovery from the report opens a preview and consumes no movement',
    (tester) async {
      final (game, controller, session) = await _openDisruptions(
        tester,
        const Size(1100, 780),
        1,
        'en',
      );
      final button = find.byKey(const ValueKey('supply-report-recovery'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(find.byKey(_report), findsNothing);
      expect(find.byKey(_openReport), findsNothing);
      expect(find.byKey(const ValueKey('confirm-move')), findsOneWidget);
      expect(controller.canConfirmMove, isTrue);
      expect(game.world.supplyLayer.isVisible, isTrue);
      expect(session.unitActionCalls, 0);
      controller.cancelInteraction();
      await tester.pumpAndSettle();
      expect(find.byKey(_openReport), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<(AonwFlameGame, MapPresentationController, FakeGameSession)>
_openDisruptions(
  WidgetTester tester,
  Size size,
  double scale,
  String locale, {
  _BypassWorkers? workers,
}) async {
  final session = _cutSession(
    extra: workers?.units ?? const [],
    roads: workers?.roads ?? const [],
  );
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(session, workers: workers),
  );
  final game = AonwFlameGame();
  addTearDown(controller.dispose);
  _setViewport(tester, size);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(locale),
      home: Scaffold(
        body: MapScreen(
          controller: controller,
          flameGameFactory: () => game,
          onReturnToMenu: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  controller.selectUnit(_unitId);
  await tester.pumpAndSettle();
  expect(find.byKey(_openReport), findsNothing);
  final toggle = find.byKey(const ValueKey('toggle-supply-map'));
  await tester.ensureVisible(toggle);
  await tester.pumpAndSettle();
  await tester.tap(toggle);
  await tester.pumpAndSettle();
  expect(
    tester.getRect(find.byKey(_openReport)).bottom,
    lessThan(size.height / 2),
  );
  await tester.tap(find.byKey(_openReport));
  await tester.pumpAndSettle();
  expect(find.byKey(_report), findsOneWidget);
  return (game, controller, session);
}

FakeGameSession _cutSession({
  bool archers = false,
  List<VisibleUnitView> extra = const [],
  List<RoadView> roads = const [],
}) {
  final scene = testMapScene(
    cols: 24,
    rows: 18,
    diplomacy: DiplomacyView(
      relations: const [
        DiplomaticRelationView(
          counterpartPlayerId: 'other',
          status: DiplomaticRelationStatusView.war,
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
    units: [
      testVisibleUnit(
        id: _unitId,
        name: 'Warrior',
        kind: VisibleUnitKind.warrior,
        coordinate: _unit,
        needsArmySupply: true,
      ),
      testVisibleUnit(
        id: 'archers',
        name: 'Oaks',
        kind: VisibleUnitKind.archer,
        coordinate: _other,
        needsArmySupply: true,
      ),
      testVisibleUnit(
        id: 'hostile',
        ownerPlayerId: 'other',
        coordinate: _gate,
        threatenedHexes: const [(col: 10, row: 7)],
      ),
      ...extra,
    ],
    cities: [testCityView(center: _city)],
    roads: [
      ...roads,
      const RoadView(
        coordinate: _gate,
        condition: TransportConditionView.operational,
        network: RoadNetworkStatusView.blockaded,
      ),
    ],
  );
  return FakeGameSession.success(
    scene,
    cityInspection: testCityInspectionView(),
    reachableResult: testReachableView(
      unitId: _unitId,
      tiles: const [
        ReachableTileView(
          coordinate: _safe,
          costUnits: 4,
          exhaustsMovement: false,
        ),
      ],
    ),
    routeResult: testRoutePlanView(
      unitId: _unitId,
      origin: _unit,
      target: _safe,
    ),
    unitActionOptionsResult: UnitActionOptionsView(
      stamp: scene.player.stamp,
      unitId: archers ? 'archers' : _unitId,
      canFortify: true,
      canSkip: true,
      canCancel: false,
      canHeal: false,
      movementUnits: 12,
      movementUnitsPerPoint: 2,
      supply: const ArmySupplyView(
        status: ArmySupplyStatusView.cut,
        source: null,
        distance: null,
        range: null,
        recoveryPerTurn: 1,
      ),
      supplyMap: ArmySupplyMapView(
        city: const {},
        road: const {_safe},
        path: archers
            ? const [_city, (col: 12, row: 7), (col: 13, row: 7), _other]
            : const [_city, _delivery, _unit],
        blockades: const {_gate},
        threatened: const {},
        pathBlockades: const [_gate],
        disconnectedRoads: const {_gate},
        cutUnitIds: const {_unitId, 'archers'},
        recovery: archers
            ? null
            : ArmySupplyRecoveryView(
                path: const [_unit, _safe],
                estimatedTurns: 1,
                totalCostUnits: 4,
                recoveryPerTurn: 2,
              ),
      ),
    ),
  );
}
