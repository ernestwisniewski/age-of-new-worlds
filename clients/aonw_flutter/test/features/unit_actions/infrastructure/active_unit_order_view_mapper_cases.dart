part of 'unit_action_options_view_mapper_test.dart';

void _activeUnitOrderMapperCases() {
  _mappedOrderCases();
  _mappedCancellationCases();
  _mappedParallelFactCases();
  _mappedEtaCases();
}

void _mappedOrderCases() {
  for (final kind in AonwActiveUnitOrderKind.values) {
    final command = _orderCommand(kind);
    test(
      'maps ${kind.name} and its native cancellation without unit-kind rules',
      () {
        final value = _mapOrders(
          _wire(
            canHeal: kind == AonwActiveUnitOrderKind.healing,
            activeOrder: _order(kind, command),
          ),
        );
        expect(value.activeOrder!.kind.name, kind.name);
        expect(value.activeOrder!.cancelCommand.name, command.name);
        expect(value.activeOrder!.canCancel, isTrue);
        for (final other in AonwActiveUnitOrderCancelCommand.values) {
          if (other == command) continue;
          expect(
            () => _mapOrders(
              _wire(
                canHeal: kind == AonwActiveUnitOrderKind.healing,
                activeOrder: _order(kind, other),
              ),
            ),
            throwsFormatException,
          );
        }
      },
    );
  }
  test('healing fact stays independent of fortification legality and mode', () {
    final busy = _mapOrders(
      _wire(
        canHeal: true,
        canFortify: false,
        fortifyBlocker: AonwCommandRejectionCode.unitBusy,
        activeOrder: _order(
          AonwActiveUnitOrderKind.workerJob,
          AonwActiveUnitOrderCancelCommand.workerJobCancel,
        ),
      ),
    );
    expect(busy.canHeal, isTrue);
    expect(busy.canFortify, isFalse);
    expect(busy.activeOrder!.kind, ActiveUnitOrderKindView.workerJob);
    for (final (kind, canHeal) in [
      (AonwActiveUnitOrderKind.healing, false),
      (AonwActiveUnitOrderKind.fortification, true),
    ]) {
      expect(
        () => _mapOrders(
          _wire(
            canHeal: canHeal,
            activeOrder: _order(
              kind,
              AonwActiveUnitOrderCancelCommand.unitCancel,
            ),
          ),
        ),
        throwsFormatException,
      );
    }
  });
}

void _mappedCancellationCases() {
  for (final kind in [
    AonwActiveUnitOrderKind.workerJob,
    AonwActiveUnitOrderKind.workerAssignment,
  ]) {
    test(
      '${kind.name} typed cancel is independent of generic cancellation',
      () {
        final value = _mapOrders(
          _wire(
            canCancel: false,
            cancelBlocker: AonwCommandRejectionCode.unitDefinitionMissing,
            maximumMovementUnits: null,
            activeOrder: _order(kind, _orderCommand(kind)),
          ),
        );
        expect(value.canCancel, isFalse);
        expect(value.activeOrder!.canCancel, isTrue);
        expect(
          () => _mapOrders(
            _wire(
              canCancel: false,
              cancelBlocker: AonwCommandRejectionCode.unitDefinitionMissing,
              maximumMovementUnits: null,
              activeOrder: _order(
                kind,
                _orderCommand(kind),
                rejection: AonwCommandRejectionCode.unitDefinitionMissing,
              ),
            ),
          ),
          throwsFormatException,
        );
      },
    );
  }
  _mappedCancellationBlockerCases();
  test('generic cancellation descriptor must match the routine blocker', () {
    for (final blocker in [null, AonwCommandRejectionCode.matchFinished]) {
      expect(
        () => _mapOrders(
          _wire(
            canCancel: false,
            cancelBlocker: AonwCommandRejectionCode.unitDefinitionMissing,
            maximumMovementUnits: null,
            activeOrder: _order(
              AonwActiveUnitOrderKind.other,
              AonwActiveUnitOrderCancelCommand.unitCancel,
              rejection: blocker,
            ),
          ),
        ),
        throwsFormatException,
      );
    }
  });
}

void _mappedCancellationBlockerCases() {
  for (final kind in [
    AonwActiveUnitOrderKind.other,
    AonwActiveUnitOrderKind.workerJob,
    AonwActiveUnitOrderKind.workerAssignment,
  ]) {
    test(
      '${kind.name} maps exact native blockers and rejects unrelated ones',
      () {
        for (final blocker in [
          AonwCommandRejectionCode.matchFinished,
          AonwCommandRejectionCode.turnPlayerNotActive,
          AonwCommandRejectionCode.stateRevisionOverflow,
          if (kind == AonwActiveUnitOrderKind.other)
            AonwCommandRejectionCode.unitDefinitionMissing,
        ]) {
          final result = _mapOrders(
            _wire(
              canCancel: false,
              cancelBlocker: blocker,
              maximumMovementUnits:
                  blocker == AonwCommandRejectionCode.unitDefinitionMissing
                  ? null
                  : 12,
              activeOrder: _order(
                kind,
                _orderCommand(kind),
                rejection: blocker,
              ),
            ),
          );
          expect(result.activeOrder!.canCancel, isFalse);
          expect(
            result.activeOrder!.cancellationRejectionCode!.name,
            blocker.name,
          );
        }
        for (final blocker in [
          AonwCommandRejectionCode.unitNotControlled,
          AonwCommandRejectionCode.workerJobNotActive,
          AonwCommandRejectionCode.workerAssignmentNotActive,
          AonwCommandRejectionCode.workerNotControlled,
          AonwCommandRejectionCode.unitBusy,
          AonwCommandRejectionCode.roadConstructionExistingRoad,
        ]) {
          expect(
            () => _mapOrders(
              _wire(
                activeOrder: _order(
                  kind,
                  _orderCommand(kind),
                  rejection: blocker,
                ),
              ),
            ),
            throwsFormatException,
          );
        }
      },
    );
  }
}

void _mappedParallelFactCases() {
  test('maps simultaneous native mode, queued movement and turn skip', () {
    final result = _mapOrders(
      _wire(
        activeOrder: _order(
          AonwActiveUnitOrderKind.workerJob,
          AonwActiveUnitOrderCancelCommand.workerJobCancel,
        ),
        queuedMove: const AonwQueuedUnitMove(futureTurns: 7),
      ),
    );
    expect(result.activeOrder!.kind, ActiveUnitOrderKindView.workerJob);
    expect(result.queuedMove!.futureTurns, 7);
    expect(result.isTurnSkipped, isTrue);
    final ordinary = _mapOrders(
      _wire(queuedMove: const AonwQueuedUnitMove(futureTurns: null)),
    );
    expect(ordinary.activeOrder, isNull);
    expect(ordinary.queuedMove, isNotNull);
    expect(ordinary.isTurnSkipped, isTrue);
    expect(_mapOrders(_wire(isTurnSkipped: false)).activeOrder, isNull);
  });
  test(
    'rejects native order facts without broad cancelable-order metadata',
    () {
      for (final wire in [
        _wire(
          hasCancelableOrder: false,
          isTurnSkipped: false,
          activeOrder: _order(
            AonwActiveUnitOrderKind.workerJob,
            AonwActiveUnitOrderCancelCommand.workerJobCancel,
          ),
        ),
        _wire(
          hasCancelableOrder: false,
          isTurnSkipped: false,
          queuedMove: const AonwQueuedUnitMove(futureTurns: null),
        ),
        _wire(hasCancelableOrder: false),
      ]) {
        expect(() => _mapOrders(wire), throwsFormatException);
      }
    },
  );
}

void _mappedEtaCases() {
  test('preserves nullable positive native future turns exactly', () {
    for (final turns in [null, 1, 9, 0xffffffff]) {
      final result = _mapOrders(
        _wire(queuedMove: AonwQueuedUnitMove(futureTurns: turns)),
      );
      expect(result.queuedMove!.futureTurns, turns);
    }
    expect(_mapOrders(_wire()).queuedMove, isNull);
  });
  test(
    'rejects invalid ETA even when SDK values were directly constructed',
    () {
      for (final turns in [0, -1, 0x100000000]) {
        expect(
          () => _mapOrders(
            _wire(queuedMove: AonwQueuedUnitMove(futureTurns: turns)),
          ),
          throwsFormatException,
        );
      }
    },
  );
}

AonwActiveUnitOrder _order(
  AonwActiveUnitOrderKind kind,
  AonwActiveUnitOrderCancelCommand command, {
  AonwCommandRejectionCode? rejection,
}) => AonwActiveUnitOrder(
  kind: kind,
  cancelCommand: command,
  cancellationRejectionCode: rejection,
);

AonwActiveUnitOrderCancelCommand _orderCommand(AonwActiveUnitOrderKind kind) =>
    switch (kind) {
      AonwActiveUnitOrderKind.workerJob =>
        AonwActiveUnitOrderCancelCommand.workerJobCancel,
      AonwActiveUnitOrderKind.workerAssignment =>
        AonwActiveUnitOrderCancelCommand.workerAssignmentCancel,
      _ => AonwActiveUnitOrderCancelCommand.unitCancel,
    };

UnitActionOptionsView _mapOrders(AonwUnitActionOptionsResult wire) =>
    const UnitActionOptionsViewMapper().options(
      wire,
      unitId: 'preview-commander',
      expectedPlayer: _player(),
      map: testMapScene().map,
    );
