import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

final _submit = find.byKey(const ValueKey('submit-diplomacy-action'));
final _confirm = find.byKey(const ValueKey('confirm-diplomacy-war'));
final _cancel = find.byKey(const ValueKey('cancel-diplomacy-war'));
final _amount = find.byKey(const ValueKey('diplomacy-amount'));
final _blocked = find.byKey(const ValueKey('diplomacy-blocked'));

void main() {
  for (final (status, action) in [
    (DiplomaticRelationStatusView.neutral, 'Friendship proposal'),
    (DiplomaticRelationStatusView.friendly, 'Message'),
    (DiplomaticRelationStatusView.hostile, 'Truce proposal'),
    (DiplomaticRelationStatusView.truce, 'Friendship proposal'),
    (DiplomaticRelationStatusView.war, 'Truce proposal'),
  ]) {
    testWidgets('a new conversation starts with $action for ${status.name}', (
      tester,
    ) async {
      final actions = <DiplomacyActionView>[];
      await tester.pumpWidget(_app(actions, status: status));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('diplomacy-action')),
          matching: find.text(action),
        ),
        findsOneWidget,
      );
      expect(find.text('Declare war'), findsNothing);
      expect(actions, isEmpty);
    });
  }

  testWidgets('war needs a fresh confirmation for the named recipient', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(actions));
    await _choose(tester, 'Declare war');
    await _tap(tester, _submit);
    final l10n = tester.element(_confirm).aonwL10n;
    expect(find.text(l10n.diplomacyConfirmWar('Beata')), findsOneWidget);
    expect(find.text(l10n.diplomacyReview('war')), findsOneWidget);
    expect(actions, isEmpty);
    final stale = tester.widget<FilledButton>(_confirm).onPressed!;
    expect(
      tester.widget<OutlinedButton>(_cancel).focusNode!.hasPrimaryFocus,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_confirm, findsNothing);
    await _tap(tester, _submit);
    stale();
    expect(actions, isEmpty);
    final current = tester.widget<FilledButton>(_confirm).onPressed!;
    await _tap(tester, _confirm);
    current();
    expect((actions.single as DeclareWarActionView).targetPlayerId, 'target');
    expect(_confirm, findsNothing);
  });

  testWidgets('the confirmation is cancelled when switching orders', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(actions));
    await _choose(tester, 'Declare war');
    await _tap(tester, _submit);
    final confirm = tester.widget<FilledButton>(_confirm).onPressed!;
    await _choose(tester, 'Gold gift');
    expect(_confirm, findsNothing);
    confirm();
    expect(actions, isEmpty);
    await tester.enterText(_amount, '24');
    await _choose(tester, 'Truce proposal');
    expect(tester.widget<TextField>(_amount).controller!.text, '0');
    await tester.enterText(_amount, '3');
    await _choose(tester, 'Gold gift');
    expect(tester.widget<TextField>(_amount).controller!.text, '24');
    await _tap(tester, _submit);
    expect((actions.single as SendGoldGiftActionView).amount, 24);
  });

  testWidgets('stale war callbacks never carry over to another context', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    for (final next in [
      _app(actions, actor: 'different'),
      _app(actions, target: 'other'),
      _app(actions, turn: 8),
      _app(actions, revision: 1),
      _app(actions, status: DiplomaticRelationStatusView.neutral),
      _app(actions, pending: true),
      _app(actions, readOnly: true),
    ]) {
      await tester.pumpWidget(_app(actions));
      await _choose(tester, 'Declare war');
      await _tap(tester, _submit);
      final stale = tester.widget<FilledButton>(_confirm).onPressed!;
      await tester.pumpWidget(next);
      // The pending state keeps animating until the command finishes.
      await tester.pump(const Duration(milliseconds: 300));
      expect(_confirm, findsNothing);
      stale();
      expect(actions, isEmpty);
    }
  });

  testWidgets('review wraps at 200% and Escape cancels without dispatch', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(actions, scale: 2));
    await _choose(tester, 'Declare war');
    await _tap(tester, _submit);
    expect(_confirm, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_confirm, findsNothing);
    expect(actions, isEmpty);
  });

  testWidgets('a truce bars war only before its projected expiry', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    for (final turn in [7, 8]) {
      await tester.pumpWidget(
        _app(actions, status: DiplomaticRelationStatusView.truce, turn: turn),
      );
      if (turn == 7) await _choose(tester, 'Declare war');
      expect(tester.widget<FilledButton>(_submit).onPressed != null, turn == 8);
    }
    await _tap(tester, _submit);
    await _tap(tester, _cancel);
    expect(actions, isEmpty);
  });

  _eligibilityCases();
}

void _eligibilityCases() {
  for (final (status, action) in [
    (DiplomaticRelationStatusView.war, 'Declare war'),
    (DiplomaticRelationStatusView.war, 'Gold gift'),
    (DiplomaticRelationStatusView.truce, 'Gold gift'),
    (DiplomaticRelationStatusView.friendly, 'Friendship proposal'),
    (DiplomaticRelationStatusView.war, 'Friendship proposal'),
    (DiplomaticRelationStatusView.neutral, 'Truce proposal'),
    (DiplomaticRelationStatusView.truce, 'Truce proposal'),
  ]) {
    testWidgets('$status explains why $action is unavailable', (tester) async {
      final actions = <DiplomacyActionView>[];
      await tester.pumpWidget(_app(actions, status: status));
      await _choose(tester, action);
      expect(_blocked, findsOneWidget);
      expect(tester.widget<FilledButton>(_submit).onPressed, isNull);
      expect(actions, isEmpty);
    });
  }

  testWidgets('only a matching outgoing proposal blocks a duplicate', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    await tester.pumpWidget(_app(actions, offerFrom: 'actor'));
    await _choose(tester, 'Friendship proposal');
    expect(tester.widget<FilledButton>(_submit).onPressed, isNull);
    await _choose(tester, 'Truce proposal');
    expect(tester.widget<FilledButton>(_submit).onPressed, isNotNull);
    await tester.pumpWidget(_app(actions, offerFrom: 'target'));
    await _choose(tester, 'Friendship proposal');
    expect(tester.widget<FilledButton>(_submit).onPressed, isNotNull);
    expect(actions, isEmpty);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String label) async {
  await _tap(tester, find.byKey(const ValueKey('diplomacy-action')));
  await _tap(tester, find.text(label).last);
}

Widget _app(
  List<DiplomacyActionView> actions, {
  String actor = 'actor',
  String target = 'target',
  DiplomaticRelationStatusView status = DiplomaticRelationStatusView.hostile,
  int revision = 0,
  int turn = 7,
  bool readOnly = false,
  bool pending = false,
  double scale = 1,
  String? offerFrom,
}) => LocalizedTestApp(
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: DiplomacyPanel(
        actorPlayerId: actor,
        playerNames: const {'target': 'Beata', 'other': 'Marco'},
        initialTargetPlayerId: target,
        currentTurn: turn,
        inspectionScope: revision,
        state: DiplomacyState(
          inFlightAction: pending ? DeclareWarActionView(target) : null,
        ),
        readOnly: readOnly,
        onAction: actions.add,
        view: DiplomacyView(
          relations: [
            DiplomaticRelationView(
              counterpartPlayerId: target,
              status: status,
              relationScore: 0,
              statusExpiresOnTurn: status == DiplomaticRelationStatusView.truce
                  ? 8
                  : null,
              lastChangedTurn: null,
              lastChangeReason: null,
            ),
          ],
          proposals: [
            if (offerFrom != null)
              DiplomaticProposalView(
                id: 'existing',
                fromPlayerId: offerFrom,
                toPlayerId: offerFrom == actor ? target : actor,
                kind: DiplomaticProposalKindView.friendship,
                createdTurn: 6,
                expiresOnTurn: 9,
                goldPayment: 0,
              ),
          ],
          messages: const [],
          resourceTradeAgreements: const [],
        ),
      ),
    ),
  ),
);
