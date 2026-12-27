import 'package:aonw_flutter/features/diplomacy/application/diplomacy_history_state.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'diplomacy_fixture.dart';

final _all = find.byKey(const ValueKey('diplomacy-target'));
final _search = find.byKey(const ValueKey('diplomacy-search'));
final _back = find.byKey(const ValueKey('diplomacy-back'));
final _amount = find.byKey(const ValueKey('diplomacy-amount'));
const _hidden = 'redacted-key';

Finder _filter(String name) => find.byKey(ValueKey(('diplomacy-filter', name)));
Finder _row(String id) => find.byKey(ValueKey(('diplomacy-contact', id)));

void main() {
  testWidgets('reply and treaty shortcuts lead with the requested terms', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await _tap(tester, _filter('replies'));
    await tester.tap(_row('player-2'));
    await tester.pump();
    final proposal = find.byKey(
      const ValueKey(('diplomatic-proposal', 'proposal-1')),
    );
    final pending = find.byKey(
      const ValueKey(('diplomatic-message', 'message-1')),
    );
    final action = find.byKey(const ValueKey('diplomacy-action'));
    expect(
      tester.getBottomLeft(proposal).dy,
      lessThan(tester.getTopLeft(pending).dy),
    );
    expect(
      tester.getBottomLeft(pending).dy,
      lessThan(tester.getTopLeft(action).dy),
    );
    expect(find.text('You receive 7 gold if you accept.'), findsOneWidget);
    final due = find.text('Expires on turn 8 (3 turns)');
    expect(find.descendant(of: pending, matching: due), findsOneWidget);
    expect(find.descendant(of: proposal, matching: due), findsOneWidget);
    await _tap(tester, _filter('treaties'));
    await tester.tap(_row('player-2'));
    await tester.pump();
    final deal = find.byKey(
      const ValueKey(('resource-trade-agreement', 'trade-1')),
    );
    expect(deal, findsOneWidget);
    expect(
      tester.getBottomLeft(deal).dy,
      lessThan(tester.getTopLeft(find.text('Relation history')).dy),
    );
    h.expectQueries(['neighbor', 'player-2']);
  });

  testWidgets('filters preserve priority and only a new selection loads data', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await _tap(tester, _all);
    _expectRows(tester, ['player-2', 'enemy', 'ally', 'neighbor', _hidden]);
    await _tap(tester, _filter('replies'));
    _expectRows(tester, ['player-2']);
    expect(find.textContaining('Replies due · 2'), findsOneWidget);
    await _tap(tester, _filter('treaties'));
    _expectRows(tester, ['player-2', 'ally']);
    expect(find.textContaining('Expires on turn 9 (4 turns)'), findsOneWidget);
    await _tap(tester, _filter('wars'));
    expect(tester.getSize(_filter('wars')).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(_filter('wars')),
      isSemantics(isSelected: true, isExpanded: true),
    );
    expect(
      tester.getSemantics(_filter('treaties')),
      isSemantics(isSelected: false, isExpanded: false),
    );
    _expectRows(tester, ['enemy']);
    h.expectQueries(['neighbor']);

    await tester.tap(_row('enemy'));
    await tester.pump();
    expect(_back, findsNothing);
    expect(find.text('Boris · War'), findsOneWidget);
    h.expectQueries(['neighbor', 'enemy']);
  });

  testWidgets('search matches disclosed names and never their private IDs', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await _tap(tester, _all);
    expect(find.text('Undisclosed participant'), findsOneWidget);
    expect(find.textContaining(_hidden), findsNothing);
    await tester.enterText(_search, _hidden);
    await tester.pump();
    _expectRows(tester, []);
    expect(find.text('No matching contacts'), findsOneWidget);
    await tester.enterText(_search, 'player-2');
    await tester.pump();
    _expectRows(tester, []);
    await tester.enterText(_search, '  aLeKs  ');
    await tester.pump();
    _expectRows(tester, ['player-2']);
    await _tap(tester, _back);
    expect(find.text('Marta · Neutral'), findsOneWidget);
    expect(h.closed, 0);
    h.expectQueries(['neighbor']);
  });

  testWidgets('Escape and reselecting the same contact preserve a gift draft', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await _tap(tester, find.byKey(const ValueKey('diplomacy-action')));
    await _tap(tester, find.text('Gold gift').last);
    await tester.enterText(_amount, '17');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _tap(tester, _filter('wars'));
    expect(_amount, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(h.closed, 0);
    expect(tester.widget<TextField>(_amount).controller!.text, '17');
    await _tap(tester, _all);
    await _tap(tester, _row('neighbor'));
    expect(tester.widget<TextField>(_amount).controller!.text, '17');
    h.expectQueries(['neighbor']);
    await tester.tap(find.byKey(const ValueKey('submit-diplomacy-action')));
    final gift = h.actions.single as SendGoldGiftActionView;
    expect((gift.targetPlayerId, gift.amount), ('neighbor', 17));
  });

  testWidgets('pending commands and a lost contact invalidate row callbacks', (
    tester,
  ) async {
    final h = await _Harness.mount(tester);
    await _tap(tester, _all);
    final button = find.descendant(
      of: _row('enemy'),
      matching: find.byType(OutlinedButton),
    );
    final stale = tester.widget<OutlinedButton>(button).onPressed!;
    await tester.pumpWidget(h.app(pending: true));
    expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
    expect(tester.widget<OutlinedButton>(_filter('wars')).onPressed, isNull);
    stale();
    await tester.pump();
    expect(_back, findsOneWidget);
    await tester.pumpWidget(h.app(lost: true));
    expect(_row('enemy'), findsNothing);
    stale();
    await tester.pump();
    expect(_back, findsOneWidget);
    await _tap(tester, _back);
    expect(find.text('Marta · Neutral'), findsOneWidget);
    h.expectQueries(['neighbor']);
  });
}

void _expectRows(WidgetTester tester, List<String> expected) {
  const ids = ['neighbor', _hidden, 'ally', 'enemy', 'player-2'];
  double top(String id) => tester.getTopLeft(_row(id)).dy;
  final rows = ids.where((id) => _row(id).evaluate().isNotEmpty).toList()
    ..sort((a, b) => top(a).compareTo(top(b)));
  expect(rows, expected);
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

final class _Harness {
  final history = <String>[];
  final offers = <String>[];
  final actions = <DiplomacyActionView>[];
  var closed = 0;

  static Future<_Harness> mount(WidgetTester tester) async {
    final h = _Harness();
    await tester.binding.setSurfaceSize(const Size(1024, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(h.app());
    await tester.pumpAndSettle();
    return h;
  }

  void expectQueries(List<String> targets) {
    expect(history, targets);
    expect(offers, targets);
    expect(actions, isEmpty);
  }

  Widget app({bool pending = false, bool lost = false}) {
    final fixture = testDiplomacyView();
    return LocalizedTestApp(
      home: Scaffold(
        body: DiplomacyPanel(
          actorPlayerId: 'player-1',
          currentTurn: 5,
          playerNames: const {
            'neighbor': 'Marta',
            'ally': 'Olga',
            'enemy': 'Boris',
            'player-2': 'Aleksandra',
          },
          onClose: () => closed++,
          onAction: actions.add,
          onInspectHistory: (id, {bool earlier = false}) => history.add(id),
          onInspectTradeOffers: offers.add,
          state: DiplomacyState(
            history: const DiplomacyHistoryState(
              counterpartPlayerId: 'neighbor',
            ),
            inFlightAction: pending
                ? const SendGoldGiftActionView(
                    targetPlayerId: 'neighbor',
                    amount: 5,
                  )
                : null,
          ),
          view: DiplomacyView(
            relations: [
              _relation('neighbor', DiplomaticRelationStatusView.neutral),
              _relation(_hidden, DiplomaticRelationStatusView.hostile),
              _relation('ally', DiplomaticRelationStatusView.truce, expiry: 9),
              if (!lost) _relation('enemy', DiplomaticRelationStatusView.war),
              ...fixture.relations,
            ],
            proposals: fixture.proposals,
            messages: fixture.messages,
            resourceTradeAgreements: fixture.resourceTradeAgreements,
          ),
        ),
      ),
    );
  }
}

DiplomaticRelationView _relation(
  String id,
  DiplomaticRelationStatusView status, {
  int? expiry,
}) => DiplomaticRelationView(
  counterpartPlayerId: id,
  status: status,
  relationScore: 0,
  statusExpiresOnTurn: expiry,
  lastChangedTurn: null,
  lastChangeReason: null,
);
