import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

final _amount = find.byKey(const ValueKey('diplomacy-amount'));
final _submit = find.byKey(const ValueKey('submit-diplomacy-action'));
final _accept = find.byKey(const ValueKey(('accept-proposal', 'offer')));

void main() {
  testWidgets(
    'a truce shortcut opens an unpaid draft for the requested opponent',
    (tester) async {
      final actions = <DiplomacyActionView>[];
      await tester.pumpWidget(_app(actions));
      await tester.pumpAndSettle();
      expect(find.text('Beata · War'), findsOneWidget);
      expect(find.text('Truce proposal'), findsOneWidget);
      expect(_gold(tester), '0');
      expect(actions, isEmpty);
      await tester.ensureVisible(_submit);
      await tester.pumpAndSettle();
      await tester.tap(_submit);
      final proposal = actions.single as SendDiplomaticProposalActionView;
      expect(proposal.targetPlayerId, 'second');
      expect(proposal.kind, DiplomaticProposalKindView.truce);
      expect(proposal.goldPayment, 0);
    },
  );

  testWidgets('refresh retains the draft for the same pair only', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(actions));
    await tester.enterText(_amount, '9');
    await tester.pumpWidget(_app(actions, revision: 2));
    expect(_gold(tester), '9');
    await tester.pumpWidget(_app(actions, target: 'first'));
    expect(_gold(tester), '0');
    await tester.enterText(_amount, '7');
    await tester.pumpWidget(_app(actions, actor: 'next', target: 'first'));
    expect(_gold(tester), '0');
    expect(actions, isEmpty);
  });

  testWidgets('no fallback to another opponent or to declaring war', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    for (final target in [null, 'missing', 'actor']) {
      await tester.pumpWidget(_app(actions, target: target));
      expect(_submit, findsNothing);
      expect(_amount, findsNothing);
    }
    await tester.pumpWidget(_app(actions));
    await tester.enterText(_amount, '6');
    for (final status in [
      DiplomaticRelationStatusView.truce,
      DiplomaticRelationStatusView.neutral,
      null,
    ]) {
      await tester.pumpWidget(_app(actions, status: status));
      expect(_submit, findsNothing);
      expect(_amount, findsNothing);
    }
    await tester.pumpWidget(_app(actions));
    expect(_gold(tester), '0');
    expect(actions, isEmpty);
  });

  group('pending proposals', _proposalTests);
}

void _proposalTests() {
  for (final incoming in [true, false]) {
    testWidgets('an existing truce replaces the draft, incoming=$incoming', (
      tester,
    ) async {
      final actions = <DiplomacyActionView>[];
      await tester.pumpWidget(_app(actions));
      await tester.enterText(_amount, '5');
      await tester.pumpWidget(_app(actions, proposals: [_offer(incoming)]));
      await tester.pumpAndSettle();
      expect(find.byType(DiplomacyProposalCard), findsOneWidget);
      expect(_amount, findsNothing);
      expect(_submit, findsNothing);
      expect(_accept, incoming ? findsOneWidget : findsNothing);
      expect(actions, isEmpty);
      if (incoming) {
        await tester.ensureVisible(_accept);
        await tester.pumpAndSettle();
        await tester.tap(_accept);
        final response = actions.single as RespondDiplomaticProposalActionView;
        expect(response.proposalId, 'offer');
        expect(response.accepted, isTrue);
      }
    });
  }

  testWidgets(
    'a truce with a different player does not suppress the selected draft',
    (tester) async {
      final actions = <DiplomacyActionView>[];
      await tester.pumpWidget(
        _app(actions, proposals: [_offer(false, target: 'first')]),
      );
      expect(_gold(tester), '0');
      expect(find.byType(DiplomacyProposalCard), findsNothing);
      expect(actions, isEmpty);
    },
  );

  testWidgets('read-only and in-flight states block sending and responding', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    for (final pending in [false, true]) {
      await tester.pumpWidget(
        _app(actions, readOnly: !pending, pending: pending),
      );
      expect(tester.widget<FilledButton>(_submit).onPressed, isNull);
      expect(tester.widget<TextField>(_amount).enabled, isFalse);
      await tester.pumpWidget(
        _app(
          actions,
          readOnly: !pending,
          pending: pending,
          proposals: [_offer(true)],
        ),
      );
      expect(tester.widget<FilledButton>(_accept).onPressed, isNull);
      expect(actions, isEmpty);
    }
  });
}

String? _gold(WidgetTester tester) =>
    tester.widget<TextField>(_amount).controller?.text;

DiplomaticProposalView _offer(bool incoming, {String target = 'second'}) =>
    DiplomaticProposalView(
      id: 'offer',
      fromPlayerId: incoming ? target : 'actor',
      toPlayerId: incoming ? 'actor' : target,
      kind: DiplomaticProposalKindView.truce,
      createdTurn: 2,
      expiresOnTurn: 8,
      goldPayment: 3,
    );

Widget _app(
  List<DiplomacyActionView> actions, {
  String actor = 'actor',
  String? target = 'second',
  int revision = 1,
  DiplomaticRelationStatusView? status = DiplomaticRelationStatusView.war,
  List<DiplomaticProposalView> proposals = const [],
  bool readOnly = false,
  bool pending = false,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  home: Scaffold(
    body: DiplomacyOverlay(
      open: true,
      showTrigger: false,
      onOpenChanged: (_) {},
      actorPlayerId: actor,
      playerNames: const {'actor': 'Bella', 'first': 'Alex', 'second': 'Beata'},
      initialTargetPlayerId: target,
      initialTruce: true,
      inspectionScope: revision,
      state: DiplomacyState(
        inFlightAction: pending
            ? const SendDiplomaticProposalActionView(
                targetPlayerId: 'second',
                kind: DiplomaticProposalKindView.truce,
                goldPayment: 0,
              )
            : null,
      ),
      readOnly: readOnly,
      onAction: actions.add,
      view: DiplomacyView(
        relations: [
          _relation('first', DiplomaticRelationStatusView.war),
          if (status != null) _relation('second', status),
        ],
        proposals: proposals,
        messages: const [],
        resourceTradeAgreements: const [],
      ),
    ),
  ),
);

DiplomaticRelationView _relation(
  String id,
  DiplomaticRelationStatusView status,
) => DiplomaticRelationView(
  counterpartPlayerId: id,
  status: status,
  relationScore: -10,
  statusExpiresOnTurn: null,
  lastChangedTurn: null,
  lastChangeReason: null,
);
