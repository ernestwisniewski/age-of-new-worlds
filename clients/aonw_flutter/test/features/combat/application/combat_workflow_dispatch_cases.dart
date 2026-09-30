part of 'combat_workflow_test.dart';

void _dispatchCases() {
  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    for (final failure in [false, true]) {
      test(
        'late attack ${failure ? 'failure' : 'success'} is silent after $field changes',
        () async {
          final h = _Harness();
          await h.acceptPreview();
          h.startAttack();
          final current = h.ready;
          h.state = current.withRecipient(
            _replacePlayer(
              current.recipient,
              stamp: _changedStamp(current.recipient.stamp, field),
            ),
          );
          final preserved = h.state;
          final count = h.publications.length;
          if (failure) {
            h.session.pendingAttack!.completeError(_transportError());
          } else {
            h.session.pendingAttack!.complete(
              CombatCommandResultView.accepted(
                player: _player(revision: 1),
                execution: _execution(_preview()),
              ),
            );
          }
          await pumpEventQueue();
          expect(h.state, same(preserved));
          expect(h.publications, hasLength(count));
          expect(h.diagnostics, isEmpty);
        },
      );
    }
  }

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('cannot confirm a preview after recipient $field changes', () async {
      final h = _Harness();
      await h.acceptPreview();
      final current = h.ready;
      h.state = current.withRecipient(
        _replacePlayer(
          current.recipient,
          stamp: _changedStamp(current.recipient.stamp, field),
        ),
      );
      expect(h.workflow.canAttack(h.state), isFalse);
      h.startAttack();
      expect(h.session.attackCalls, 0);
    });
  }

  for (final change in [
    'actor',
    'scope',
    'scope-return',
    'selection',
    'lost-control',
    'removed-attacker',
    'cancel',
  ]) {
    test('cannot confirm a preview after $change', () async {
      final h = _Harness();
      await h.acceptPreview();
      _changePendingContext(h, change);
      expect(h.workflow.canAttack(h.state), isFalse);
      h.startAttack();
      expect(h.session.attackCalls, 0);
    });
  }

  for (final change in [
    'removed',
    'identity',
    'coordinate',
    'hidden',
    'discovered',
  ]) {
    test('cannot confirm when target becomes $change', () async {
      final h = _Harness();
      await h.acceptPreview();
      final current = h.ready;
      h.state = current.withRecipient(
        _replacePlayer(
          current.recipient,
          removeTarget: change == 'removed',
          targetId: change == 'identity' ? 'replacement' : 'defender',
          targetCoordinate: change == 'coordinate'
              ? (col: 2, row: 1)
              : (col: 1, row: 0),
          visibility: switch (change) {
            'hidden' => MapFogVisibilityView.hidden,
            'discovered' => MapFogVisibilityView.discovered,
            _ => MapFogVisibilityView.visible,
          },
        ),
      );
      expect(h.workflow.canAttack(h.state), isFalse);
      h.startAttack();
      expect(h.session.attackCalls, 0);
    });
  }

  test(
    'already disposed preview and attack entry points send no requests',
    () async {
      final unopened = _Harness()..disposed = true;
      unopened.startPreview();
      expect(unopened.session.previewCalls, 0);
      expect(unopened.publications, isEmpty);
      final h = _Harness();
      await h.acceptPreview();
      h.disposed = true;
      h.startAttack();
      expect(h.session.attackCalls, 0);
    },
  );

  for (final change in [
    'scope',
    'scope-return',
    'actor',
    'lost-control',
    'cancel',
    'disposed',
  ]) {
    for (final failure in [false, true]) {
      test(
        'late attack ${failure ? 'failure' : 'success'} is silent after $change',
        () async {
          final h = _Harness();
          await h.acceptPreview();
          h.startAttack();
          _changePendingContext(h, change);
          final preserved = h.state;
          final count = h.publications.length;
          if (failure) {
            h.session.pendingAttack!.completeError(_transportError());
          } else {
            h.session.pendingAttack!.complete(
              CombatCommandResultView.accepted(
                player: _player(revision: 1),
                execution: _execution(_preview()),
              ),
            );
          }
          await pumpEventQueue();
          expect(h.state, same(preserved));
          expect(h.publications, hasLength(count));
          expect(h.diagnostics, isEmpty);
        },
      );
    }
  }

  test(
    'pending attack locks confirmation and dispatches exact preview once',
    () async {
      final h = _Harness();
      await h.acceptPreview();
      final preview = h.ready.interaction.combat!.preview;
      h.startAttack();
      expect(h.workflow.canAttack(h.state), isFalse);
      h.startAttack();
      expect(h.session.attackCalls, 1);
      expect(h.session.attackRequests.single.revision, 0);
      expect(h.session.attackRequests.single.attack.preview, same(preview));
      expect(
        h.session.attackRequests.single.attack.cityConquestAction,
        CityConquestActionView.capture,
      );
      h.session.pendingAttack!.complete(
        const CombatCommandResultView.rejected(
          rejectionCode: CombatRejectionCodeView.attackTargetOutOfRange,
        ),
      );
      await pumpEventQueue();
      expect(h.ready.interaction.combat!.commandPending, isFalse);
      expect(
        h.ready.interaction.combat!.failure?.rejectionCode,
        CombatRejectionCodeView.attackTargetOutOfRange,
      );
    },
  );
}
