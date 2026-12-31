part of 'map_turn_withdrawal_test.dart';

final class _Harness {
  _Harness(this.session, this.movement, this.readOnly);

  final FakeGameSession session;
  final MovementSessionPort? movement;
  final bool readOnly;
  final input = TestMapInputSource();
  final game = AonwFlameGame();
  late final capabilities = testGameSessionCapabilities(
    session,
    movement: movement,
  );
  late final controller = MapPresentationController(
    capabilities: readOnly
        ? capabilities.forViewer(map: session)
        : capabilities,
  );
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> open(WidgetTester tester) async {
    await tester.tap(_end);
    await tester.pumpAndSettle();
    expect(_review, findsOneWidget);
    expect(session.endTurnCalls, 0);
  }

  static Future<_Harness> mount(
    WidgetTester tester, {
    bool automatic = false,
    bool gamepad = true,
    bool pending = false,
    bool hidden = false,
    int due = 9,
    MediaQueryData? display,
    MovementSessionPort? movement,
    FakeGameSession? session,
    bool readOnly = false,
  }) async {
    final h = _Harness(
      session ?? _session(pending, hidden, due),
      movement,
      readOnly,
    );
    addTearDown(h.controller.dispose);
    addTearDown(h.input.close);
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    await settings.update(
      ClientSettings.defaults.copyWith(
        gamepad: ClientGamepadSettings(enabled: gamepad),
        automation: ClientAutomationSettings(
          advanceActions: false,
          endTurn: automatic,
        ),
      ),
    );
    await settings.load();
    final routes = RouteObserver<ModalRoute<void>>();
    final media =
        display ??
        const MediaQueryData(size: Size(1000, 800), disableAnimations: true);
    await tester.binding.setSurfaceSize(media.size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ClientSettingsScope(
        controller: settings,
        child: LocalizedTestApp(
          navigatorObservers: [routes],
          home: MediaQuery(
            data: media,
            child: Scaffold(
              body: MapScreen(
                onReturnToMenu: display == null ? null : () {},
                routeObserver: routes,
                controller: h.controller,
                inputSource: h.input,
                flameGameFactory: () => h.game,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return h;
  }
}

FakeGameSession _session(bool pending, bool hidden, int due) {
  final movement = pending ? 12 : 0;
  final base = testMapScene(
    cols: 10,
    rows: 6,
    units: [
      testVisibleUnit(
        id: 'merchant',
        name: 'Merchant',
        kind: VisibleUnitKind.merchant,
        coordinate: _stack,
        movementUnits: 0,
      ),
      testVisibleUnit(coordinate: _stack, movementUnits: movement),
      testVisibleUnit(
        id: 'foreign',
        ownerPlayerId: 'other',
        coordinate: (col: 2, row: 1),
      ),
      testVisibleUnit(
        id: 'distant',
        coordinate: (col: 7, row: 3),
        movementUnits: 0,
      ),
    ],
  );
  final player = targetFeedbackPlayer(
    promisedWithdrawal(base.player, due: due),
    fog: hidden
        ? MapFogView(
            enabled: true,
            discoveredHexes: const [_stack, (col: 3, row: 1)],
            visibleHexes: const [_stack],
          )
        : null,
  );
  final session = FakeGameSession.success(
    base.withPlayer(player),
    reachableResult: testReachableView(
      availableMovementUnits: movement,
      tiles: movement > 0 ? withdrawalTiles : const [],
    ),
    turnFailure: const TurnSessionException(
      code: 'offline',
      message: 'Unavailable',
    ),
  );
  session.pendingTurnActionsResult = PendingTurnActionsView(
    stamp: player.stamp,
    actorPlayerId: player.actorPlayerId,
    canActivate: true,
    actions: [
      if (pending)
        const PendingUnitTurnActionView(unitId: _commander, coordinate: _stack),
    ],
  );
  return session;
}
