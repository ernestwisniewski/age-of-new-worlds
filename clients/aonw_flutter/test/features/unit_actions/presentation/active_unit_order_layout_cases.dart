part of 'active_unit_order_toolbar_test.dart';

const _cancelKey = ValueKey(('unit-action', 'cancel'));
const _skipKey = ValueKey(('unit-action', 'skip'));

void _layoutCases() {
  testWidgets(
    'reordering the same activities changes only the primary button',
    (tester) async {
      final unit = testVisibleUnit(
        id: 'native-unit',
        kind: VisibleUnitKind.worker,
        posture: VisibleUnitPosture.fortified,
        workerJob: const RoadConstructionJobView(
          target: (col: 0, row: 0),
          remainingTurns: 1,
          totalTurns: 2,
        ),
        workerAssignment: (col: 1, row: 0),
      );
      final candidates = _candidates(unit);
      final original = _options(orders: candidates);
      final reversed = _options(orders: candidates.reversed.toList());
      expect(_commands(original), _commands(reversed));
      expect(
        _commands(original),
        containsAll(ActiveUnitOrderCancelCommandView.values),
      );
      var calls = 0;
      for (final (options, icon, caption) in [
        (original, AonwToolbarIconData.close, 'Cancel improvement build'),
        (reversed, AonwToolbarIconData.heartPlus, 'Stop healing'),
      ]) {
        await _pump(
          tester,
          options: options,
          onCancel: () => calls++,
          onRoutine: (_) => calls++,
        );
        final button = tester.widget<AonwToolbarButton>(find.byKey(_cancelKey));
        expect(button.label, caption);
        expect(button.icon, icon);
        expect(button.onPressed, isNotNull);
        expect(find.byKey(_skipKey), findsNothing);
        expect(calls, 0);
      }
      await tester.tap(find.byKey(_cancelKey));
      expect(calls, 1);
    },
  );

  testWidgets(
    'a saved merchant route and a skipped move keep routine controls',
    (tester) async {
      for (final route in [true, false]) {
        final unit = VisibleUnitView(
          id: 'native-unit',
          ownerPlayerId: 'player',
          kind: VisibleUnitKind.merchant,
          name: 'Merchant',
          coordinate: (col: 0, row: 0),
          movementUnits: 0,
          posture: VisibleUnitPosture.active,
          merchantRouteDestinationCityId: route ? 'port' : null,
          queuedTarget: route ? null : (col: 1, row: 0),
        );
        final orders = _candidates(
          unit,
          pending: route
              ? null
              : const PendingUnitTurnSkipView(
                  unitId: 'native-unit',
                  restoreMovementUnits: 2,
                ),
        );
        final actions = <UnitActionKindView>[];
        await _pump(
          tester,
          options: _options(
            orders: orders,
            skipped: !route,
            move: route ? null : const QueuedUnitMoveView(futureTurns: 2),
          ),
          onRoutine: actions.add,
          onCancel: () => fail('Unexpected exclusive order'),
        );
        expect(find.byKey(_cancelKey), findsNothing);
        final skip = tester.widget<AonwToolbarButton>(find.byKey(_skipKey));
        expect(skip.selected, !route);
        expect(actions, isEmpty);
        await tester.tap(find.byKey(_skipKey));
        expect(actions, [
          route ? UnitActionKindView.skip : UnitActionKindView.cancel,
        ]);
      }
    },
  );

  _captionCases();
  testWidgets(
    'five Polish controls match the archived 1x HUD',
    _archivedControls,
  );
}

Set<Object> _commands(UnitActionOptionsView options) => {
  for (final action in UnitActionKindView.values)
    if (options.permits(action)) action,
  for (final order in options.activeOrders)
    if (order.canCancel) order.cancelCommand,
};

List<ActiveUnitOrderView> _candidates(
  VisibleUnitView unit, {
  PendingActionView? pending,
}) => activeUnitOrders(
  unit: unit,
  pendingAction: pending,
  founderUnitId: null,
  canHeal: true,
  unitCancelRejection: null,
  jobCancelRejection: null,
  assignmentCancelRejection: null,
);

void _captionCases() {
  for (final (selection, label) in const <(PendingActionView, String)>[
    (
      PendingAttackTargetingView(unitId: 'native-unit', defender: null),
      'Cancel attack',
    ),
    (
      PendingWorkerActionSelectionView(
        unitId: 'native-unit',
        improvement: null,
      ),
      'Cancel improvement build',
    ),
    (
      PendingMerchantTradeRouteSelectionView(unitId: 'native-unit'),
      'Cancel trade route selection',
    ),
    (
      PendingMerchantMoveToCitySelectionView(unitId: 'native-unit'),
      'Cancel city travel',
    ),
    (
      PendingCommanderMergeSelectionView(unitId: 'native-unit'),
      'Cancel troop merge',
    ),
  ]) {
    testWidgets('selection caption matches the archive for $label', (
      tester,
    ) async {
      final orders = _candidates(
        testVisibleUnit(
          id: 'native-unit',
          posture: VisibleUnitPosture.fortified,
        ),
        pending: selection,
      );
      expect(
        orders.first.cancelCommand,
        ActiveUnitOrderCancelCommandView.unitCancel,
      );
      await _pump(
        tester,
        options: _options(orders: orders),
        onCancel: () {},
      );
      _checkCaption(tester, label);
    });
  }

  testWidgets('Polish work and French trade captions fit at normal scale', (
    tester,
  ) async {
    await _pump(
      tester,
      locale: const Locale('pl'),
      options: _options(
        order: _order(ActiveUnitOrderKindView.workerAssignment),
      ),
    );
    _checkCaption(tester, 'Zakończ pracę');
    final orders = _candidates(
      testVisibleUnit(id: 'native-unit'),
      pending: const PendingMerchantTradeRouteSelectionView(
        unitId: 'native-unit',
      ),
    );
    await _pump(
      tester,
      locale: const Locale('fr'),
      options: _options(orders: orders),
    );
    _checkCaption(tester, "Annuler la sélection de l'itinéraire commercial");
  });
}

void _checkCaption(WidgetTester tester, String label) {
  final finder = find.byKey(_cancelKey);
  final button = tester.widget<AonwToolbarButton>(finder);
  expect(button.label, label);
  expect(button.tooltip, label);
  expect(button.icon, AonwToolbarIconData.close);
  expect(tester.getSize(finder).height, 48);
  final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
  expect(paragraph.didExceedMaxLines, isFalse, reason: label);
}

// The reference was rendered with the archived SelectionCommandChip at
// c6473641. Keep this sample independent of the current client's goldens.
Future<void> _archivedControls(WidgetTester tester) async {
  const panel = Key('archived-controls');
  final orders = [
    _order(ActiveUnitOrderKindView.founding),
    _order(ActiveUnitOrderKindView.healing),
    _order(ActiveUnitOrderKindView.workerJob),
    _order(ActiveUnitOrderKindView.workerAssignment),
    _order(
      ActiveUnitOrderKindView.workerJob,
      rejection:
          ActiveUnitOrderCancellationRejectionCodeView.turnPlayerNotActive,
    ),
  ];
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: const Locale('pl'),
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Lato'),
      home: Scaffold(
        body: Builder(
          builder: (context) => RepaintBoundary(
            key: panel,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final order in orders)
                  SizedBox(
                    width: 400,
                    height: 96,
                    child: ColoredBox(
                      color: const Color(0xff0a0a0f),
                      child: Center(
                        child: routineUnitToolbarButtons(
                          context.aonwL10n,
                          _options(order: order),
                          true,
                          (_) {},
                          onCancelActiveOrder: () {},
                        ).single,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await expectLater(
    find.byKey(panel),
    matchesGoldenFile(archivedGolden('archived_active_orders_pl.png')),
  );
}
