import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_contacts.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only known counterparts and open incoming decisions count', () {
    final first = _relation('first');
    final view = DiplomacyView(
      relations: [
        _relation('me'),
        first,
        _relation('first', status: DiplomaticRelationStatusView.war),
        _relation('second'),
      ],
      proposals: [
        _proposal('first', 'me', 9),
        _proposal('first', 'me', 5),
        _proposal('me', 'first', 6),
        _proposal('hidden', 'me', 7),
      ],
      messages: [
        _message('first', 'me', 7),
        _message('first', 'me', 6, awaiting: false),
        _message('second', 'me', 5),
        _message('first', 'second', 6),
        _message('me', 'second', 8),
      ],
      resourceTradeAgreements: const [],
    );
    final rows = DiplomacyContact.summarize(view, 'me', 5);
    expect(rows.map((row) => row.id), ['first', 'second']);
    expect(rows.first.relation, same(first));
    expect(rows.first.atWar, isFalse);
    expect((rows.first.replyCount, rows.first.replyDeadline), (2, 7));
    expect((rows.last.replyCount, rows.last.replyDeadline), (0, null));
    final later = DiplomacyContact.summarize(view, 'me', 7);
    expect((later.first.replyCount, later.first.replyDeadline), (1, 9));
    expect(rows.first.replyCount, 2);
  });

  test(
    'exchange legs count once per contact and only active deals contribute',
    () {
      final view = DiplomacyView(
        relations: [_relation('one'), _relation('two'), _relation('three')],
        proposals: const [],
        messages: const [],
        resourceTradeAgreements: [
          _trade('one', 'me', 4, exchange: 'pair'),
          _trade('me', 'one', 4, exchange: 'pair'),
          _trade('one', 'me', 6),
          _trade('me', 'one', 2),
          _trade('me', 'two', 3, exchange: 'other'),
          _trade('two', 'me', 3, exchange: 'other'),
          _trade('me', 'three', 0),
          _trade('one', 'three', 1),
          _trade('hidden', 'me', 1),
        ],
      );
      final rows = DiplomacyContact.summarize(view, 'me', 20);
      expect(rows.map((r) => (r.id, r.tradeCount, r.tradeTurns, r.hasTreaty)), [
        ('one', 3, 2, true),
        ('two', 1, 3, true),
        ('three', 0, null, false),
      ]);
    },
  );

  test('a timed truce and proposal end on the expiry turn', () {
    final view = DiplomacyView(
      relations: [
        _relation('one', status: DiplomaticRelationStatusView.truce, expiry: 8),
      ],
      proposals: [_proposal('one', 'me', 8)],
      messages: const [],
      resourceTradeAgreements: const [],
    );
    DiplomacyContact at(int? turn) =>
        DiplomacyContact.summarize(view, 'me', turn).single;
    for (final turn in [null, 7]) {
      expect(at(turn).hasTreaty, isTrue);
      expect(at(turn).replyDeadline, 8);
    }
    for (final turn in [8, 9]) {
      expect(at(turn).hasTreaty, isFalse);
      expect(at(turn).replyCount, 0);
    }
  });

  test(
    'replies by expiry precede wars, treaties and other contacts with stable ties',
    () {
      final view = DiplomacyView(
        relations: [
          _relation('neutral'),
          _relation('truce', status: DiplomaticRelationStatusView.truce),
          _relation('war', status: DiplomaticRelationStatusView.war),
          _relation('late'),
          _relation('z'),
          _relation('a'),
          _relation('trade'),
          _relation('hostile', status: DiplomaticRelationStatusView.hostile),
        ],
        proposals: [_proposal('late', 'me', 12), _proposal('a', 'me', 8)],
        messages: [_message('z', 'me', 8)],
        resourceTradeAgreements: [_trade('me', 'trade', 2)],
      );
      final rows = DiplomacyContact.summarize(view, 'me', 7);
      expect(rows.map((row) => row.id), [
        'z',
        'a',
        'late',
        'war',
        'truce',
        'trade',
        'neutral',
        'hostile',
      ]);
      expect(rows.where((row) => row.atWar).single.id, 'war');
      expect(rows.where((row) => row.hasTreaty).map((row) => row.id), [
        'truce',
        'trade',
      ]);
      expect(view.relations.first.counterpartPlayerId, 'neutral');
    },
  );
}

DiplomaticRelationView _relation(
  String id, {
  DiplomaticRelationStatusView status = DiplomaticRelationStatusView.neutral,
  int? expiry,
}) => DiplomaticRelationView(
  counterpartPlayerId: id,
  status: status,
  relationScore: 0,
  statusExpiresOnTurn: expiry,
  lastChangedTurn: null,
  lastChangeReason: null,
);

DiplomaticProposalView _proposal(String from, String to, int expiry) =>
    DiplomaticProposalView(
      id: '$from-$to-$expiry',
      fromPlayerId: from,
      toPlayerId: to,
      kind: DiplomaticProposalKindView.friendship,
      createdTurn: 2,
      expiresOnTurn: expiry,
      goldPayment: 0,
    );

DiplomaticMessageView _message(
  String from,
  String to,
  int expiry, {
  bool awaiting = true,
}) => DiplomaticMessageView(
  id: '$from-$to-$expiry',
  fromPlayerId: from,
  toPlayerId: to,
  topic: DiplomaticMessageTopicView.avoidEscalation,
  category: DiplomaticMessageCategoryView.cooperation,
  createdTurn: 2,
  expiresOnTurn: expiry,
  response: awaiting ? null : DiplomaticMessageResponseView.neutral,
  awaitingResponse: awaiting,
  respondedTurn: awaiting ? null : 4,
  relationScoreDelta: 0,
  relationScoreAfter: awaiting ? null : 0,
  promiseDueTurn: null,
  promiseBroken: false,
);

ResourceTradeAgreementView _trade(
  String from,
  String to,
  int turns, {
  String? exchange,
}) => ResourceTradeAgreementView(
  id: '$from-$to-$turns',
  exporterPlayerId: from,
  importerPlayerId: to,
  resource: MapResource.iron,
  goldPerTurn: exchange == null ? 3 : 0,
  remainingTurns: turns,
  amountPerTurn: 1,
  exchangeGroupId: exchange,
);
