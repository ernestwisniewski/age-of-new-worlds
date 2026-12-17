part of 'unit_action_options_view_mapper_test.dart';

const _job = RoadConstructionJobView(
  target: (col: 0, row: 0),
  remainingTurns: 1,
  totalTurns: 2,
);
const _assignment = (col: 1, row: 0);
typedef _Code = AonwCommandRejectionCode;

void _activeUnitOrderMapperCases() {
  test('combines the stamped selection, founding draft and activities', () {
    final unit = testVisibleUnit(
      kind: VisibleUnitKind.worker,
      posture: VisibleUnitPosture.autoWorking,
      workerJob: _job,
      workerAssignment: _assignment,
      excavatingArtifactId: 'artifact',
    );
    final selection = PendingWorkerActionSelectionView(
      unitId: unit.id,
      improvement: null,
    );
    final scene = testMapScene(
      units: [unit],
      pendingAction: selection,
      cityFoundingDraft: CityFoundingDraftView(
        founderUnitId: unit.id,
        center: unit.coordinate,
        controlledHexes: [unit.coordinate],
      ),
    );
    final result = _mapOrders(
      _wire(jobBlocker: null, assignmentBlocker: null, isTurnSkipped: false),
      player: scene.player,
    );
    expect(result.activeOrder!.pendingSelection, same(selection));
    expect(result.activeOrders.map((order) => order.kind), [
      ActiveUnitOrderKindView.other,
      ActiveUnitOrderKindView.founding,
      ActiveUnitOrderKindView.autoWork,
      ActiveUnitOrderKindView.workerJob,
      ActiveUnitOrderKindView.workerAssignment,
      ActiveUnitOrderKindView.excavation,
    ]);
    expect(result.activeOrders.clear, throwsUnsupportedError);
  });

  test(
    'an imported job retains its own command when generic cancel is blocked',
    () {
      final unit = testVisibleUnit(
        posture: VisibleUnitPosture.fortified,
        workerJob: _job,
      );
      final result = _mapOrders(
        _wire(
          canHeal: true,
          canCancel: false,
          cancelBlocker: _Code.unitDefinitionMissing,
          jobBlocker: null,
          isTurnSkipped: false,
        ),
        player: testMapScene(units: [unit]).player,
      );
      expect(result.activeOrder!.kind, ActiveUnitOrderKindView.healing);
      expect(result.activeOrder!.canCancel, isFalse);
      expect(result.activeOrders.last.canCancel, isTrue);
      expect(
        result.activeOrders.last.cancelCommand,
        ActiveUnitOrderCancelCommandView.workerJobCancel,
      );
    },
  );

  test('lifecycle and overflow keep both typed actions disabled', () {
    for (final code in [
      _Code.turnPlayerNotActive,
      _Code.matchFinished,
      _Code.stateRevisionOverflow,
    ]) {
      final result = _mapOrders(
        _wire(
          canCancel: false,
          cancelBlocker: code,
          jobBlocker: code,
          assignmentBlocker: code,
        ),
        player: testMapScene(
          units: [
            testVisibleUnit(workerJob: _job, workerAssignment: _assignment),
          ],
        ).player,
      );
      expect(result.activeOrders, hasLength(2));
      for (final order in result.activeOrders) {
        expect(order.cancellationRejectionCode!.name, code.name);
      }
    }
  });

  test('a lifecycle rejection alone does not invent a worker activity', () {
    const code = _Code.matchFinished;
    final result = _mapOrders(
      _wire(
        canCancel: false,
        cancelBlocker: code,
        jobBlocker: code,
        assignmentBlocker: code,
        hasCancelableOrder: false,
        isTurnSkipped: false,
      ),
    );
    expect(result.activeOrder, isNull);
  });

  _rejectedOrderCases();
  _queuedOrderCases();
}

void _rejectedOrderCases() {
  test('rejects worker preflights that disagree with the projection', () {
    for (final (unit, wire) in [
      (testVisibleUnit(), _wire(jobBlocker: null)),
      (testVisibleUnit(), _wire(assignmentBlocker: null)),
      (testVisibleUnit(workerJob: _job), _wire()),
      (testVisibleUnit(workerAssignment: _assignment), _wire()),
      (
        testVisibleUnit(workerJob: _job),
        _wire(jobBlocker: _Code.workerAssignmentNotActive),
      ),
      (
        testVisibleUnit(workerAssignment: _assignment),
        _wire(assignmentBlocker: _Code.unitDefinitionMissing),
      ),
      (
        testVisibleUnit(workerJob: _job),
        _wire(jobBlocker: _Code.movePathNotFound),
      ),
    ]) {
      expect(
        () => _mapOrders(wire, player: testMapScene(units: [unit]).player),
        throwsFormatException,
      );
    }
  });

  test(
    'rejects missing cancelable metadata even for directly constructed responses',
    () {
      for (final wire in [
        _wire(
          hasCancelableOrder: false,
          isTurnSkipped: false,
          queuedMove: const AonwQueuedUnitMove(futureTurns: null),
        ),
        _wire(hasCancelableOrder: false),
      ]) {
        expect(() => _mapOrders(wire), throwsFormatException);
      }
      expect(
        () => _mapOrders(
          _wire(hasCancelableOrder: false, isTurnSkipped: false),
          player: testMapScene(
            units: [testVisibleUnit(posture: VisibleUnitPosture.fortified)],
          ).player,
        ),
        throwsFormatException,
      );
    },
  );
}

void _queuedOrderCases() {
  test(
    'queued movement and reversible skip coexist without an exclusive order',
    () {
      for (final turns in [null, 1, 9, 0xffffffff]) {
        final result = _mapOrders(
          _wire(queuedMove: AonwQueuedUnitMove(futureTurns: turns)),
        );
        expect(result.queuedMove!.futureTurns, turns);
        expect(result.activeOrder, isNull);
        expect(result.isTurnSkipped, isTrue);
      }
      expect(_mapOrders(_wire()).queuedMove, isNull);
    },
  );
  test('rejects invalid ETA even for directly constructed responses', () {
    for (final turns in [0, -1, 0x100000000]) {
      expect(
        () => _mapOrders(
          _wire(queuedMove: AonwQueuedUnitMove(futureTurns: turns)),
        ),
        throwsFormatException,
      );
    }
  });
}

UnitActionOptionsView _mapOrders(
  AonwUnitActionOptionsResult wire, {
  PlayerMapView? player,
}) => const UnitActionOptionsViewMapper().options(
  wire,
  unitId: 'preview-commander',
  expectedPlayer: player ?? _player(),
  map: testMapScene().map,
);
