part of 'combat_workflow_test.dart';

void _publicationCases() {
  for (final change in ['scope-return', 'disposed', 'target']) {
    test(
      'preview dispatch rechecks $change after synchronous pending publication',
      () async {
        final h = _Harness();
        h.afterPublication = (_) => _changePublishedContext(h, change);
        h.startPreview(
          expectedTarget: const CombatTargetView(
            kind: CombatTargetKindView.unit,
            id: 'defender',
          ),
        );
        await pumpEventQueue();
        expect(h.session.previewCalls, 0);
        expect(h.publications, hasLength(1));
        expect(h.diagnostics, isEmpty);
      },
    );

    test(
      'attack dispatch rechecks $change after synchronous pending publication',
      () async {
        final h = _Harness();
        await h.acceptPreview();
        h.afterPublication = (_) => _changePublishedContext(h, change);
        h.startAttack();
        await pumpEventQueue();
        expect(h.session.attackCalls, 0);
        expect(h.publications, hasLength(3));
        expect(h.diagnostics, isEmpty);
      },
    );
  }
}

void _changePublishedContext(_Harness h, String change) {
  if (change != 'target') {
    _changePendingContext(h, change);
    return;
  }
  final current = h.ready;
  h.state = current.withRecipient(
    _replacePlayer(current.recipient, targetId: 'replacement'),
  );
}
