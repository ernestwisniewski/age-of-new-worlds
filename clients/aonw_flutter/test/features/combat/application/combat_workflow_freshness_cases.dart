part of 'combat_workflow_test.dart';

void _freshnessCases() {
  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test(
      'returned preview must match requested $field before confirmation',
      () async {
        final h = _Harness()..startPreview();
        h.previewReply.complete(
          _preview(stamp: _changedStamp(testSessionStamp(), field)),
        );
        await pumpEventQueue();
        expect(h.ready.interaction.combat?.preview, isNull);
        expect(
          h.ready.interaction.combat?.failure?.code,
          CombatFailureCode.responseIncompatible,
        );
        h.startAttack();
        expect(h.session.attackCalls, 0);
      },
    );
  }

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    for (final failure in [false, true]) {
      test(
        'late preview ${failure ? 'failure' : 'success'} is silent after $field changes',
        () async {
          final h = _Harness()..startPreview();
          final current = h.ready;
          h.state = current.withRecipient(
            _replacePlayer(
              current.recipient,
              stamp: _changedStamp(current.recipient.stamp, field),
            ),
          );
          final preserved = h.state;
          if (failure) {
            h.previewReply.completeError(_transportError());
          } else {
            h.previewReply.complete(_preview());
          }
          await pumpEventQueue();
          expect(h.state, same(preserved));
          expect(h.publications, hasLength(1));
          expect(h.diagnostics, isEmpty);
        },
      );
    }
  }

  for (final change in [
    'actor',
    'scope',
    'scope-return',
    'selection',
    'lost-control',
    'removed-attacker',
    'cancel',
    'disposed',
    'loading',
  ]) {
    for (final failure in [false, true]) {
      test(
        'late preview ${failure ? 'failure' : 'success'} is silent after $change',
        () async {
          final h = _Harness()..startPreview();
          _changePendingContext(h, change);
          final preserved = h.state;
          if (failure) {
            h.previewReply.completeError(_transportError());
          } else {
            h.previewReply.complete(_preview());
          }
          await pumpEventQueue();
          expect(h.state, same(preserved));
          expect(h.publications, hasLength(1));
          expect(h.diagnostics, isEmpty);
        },
      );
    }
  }

  test(
    'the response must match the exact expected target, not only coordinate',
    () async {
      final h = _Harness();
      h.state = h.ready.withRecipient(
        _replacePlayer(
          h.ready.recipient,
          secondTargetCoordinate: (col: 1, row: 0),
        ),
      );
      h.startPreview(
        expectedTarget: const CombatTargetView(
          kind: CombatTargetKindView.unit,
          id: 'defender-2',
        ),
      );
      expect(h.session.previewCalls, 1);
      h.previewReply.complete(_preview());
      await pumpEventQueue();
      expect(h.ready.interaction.combat?.preview, isNull);
      expect(
        h.ready.interaction.combat?.failure?.code,
        CombatFailureCode.responseIncompatible,
      );
      expect(h.workflow.canAttack(h.state), isFalse);
      h.startAttack();
      expect(h.session.attackCalls, 0);
    },
  );

  test(
    'a current transport failure is reported with its diagnostic cause',
    () async {
      final h = _Harness()..startPreview();
      h.previewReply.completeError(_transportError());
      await pumpEventQueue();
      expect(
        h.ready.interaction.combat?.failure?.code,
        CombatFailureCode.requestFailed,
      );
      expect(h.diagnostics, ['engine_session_request_failed']);
    },
  );
}

void _changePendingContext(_Harness h, String change) {
  final current = h.ready;
  switch (change) {
    case 'actor':
      h.state = current.withRecipient(
        _replacePlayer(current.recipient, actor: 'another-player'),
      );
    case 'scope':
      h.scope += 1;
    case 'scope-return':
      h.scope += 1;
      h.state = current.withRecipient(
        _replacePlayer(current.recipient, actor: 'another-player'),
      );
      h.scope += 1;
      h.state = current;
    case 'selection':
      h.state = current.withInteraction(
        current.interaction.copyWith(selectedUnitId: 'defender-2'),
      );
    case 'lost-control':
      h.state = current.withRecipient(
        _replacePlayer(current.recipient, loseControl: true),
      );
    case 'removed-attacker':
      h.state = current.withRecipient(
        _replacePlayer(current.recipient, removeAttacker: true),
      );
    case 'cancel':
      h.workflow.invalidate();
      h.state = current.withInteraction(
        current.interaction.copyWith(clearCombat: true),
      );
    case 'disposed':
      h.disposed = true;
    case 'loading':
      h.state = const GameSessionLoading();
  }
}

CombatSessionException _transportError() => CombatSessionException(
  code: 'engine_session_request_failed',
  message: 'Transport failed',
  diagnosticCause: StateError('failed request'),
);
