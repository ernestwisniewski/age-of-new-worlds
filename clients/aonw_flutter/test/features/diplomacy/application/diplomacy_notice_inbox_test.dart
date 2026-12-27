import 'package:aonw_flutter/features/diplomacy/application/diplomacy_notice_inbox.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import '../presentation/diplomacy_fixture.dart';

void main() {
  test(
    'queues only recipient requests and follows engine response availability',
    () {
      final inbox = DiplomacyNoticeInbox();
      final session = Object();
      inbox.observe(_player(), session: session, enabled: true);
      expect(inbox.count, 2);
      expect(inbox.current!.key, ('proposal', 'proposal-1'));
      inbox.dismiss();
      expect(inbox.current!.key, ('message', 'message-1'));
      inbox.minimized = true;
      inbox.observe(_player(revision: 1), session: session, enabled: true);
      expect(inbox.count, 1);
      expect(inbox.minimized, isTrue);
      inbox.observe(
        _player(revision: 2, available: false),
        session: session,
        enabled: true,
      );
      expect(inbox.current, isNull);
      expect(inbox.minimized, isFalse);
      inbox.observe(_player(revision: 3), session: session, enabled: true);
      expect(inbox.current!.key, ('message', 'message-1'));
    },
  );
  test(
    'minimized requests disappear at expiry even with stale availability',
    () {
      final inbox = DiplomacyNoticeInbox();
      final session = Object();
      inbox.observe(_player(), session: session, enabled: true);
      expect(inbox.count, 2);
      inbox.minimized = true;
      for (final turn in [8, 50]) {
        inbox.observe(
          _player(revision: turn, turn: turn),
          session: session,
          enabled: true,
        );
        expect(inbox.count, 0);
        expect(inbox.minimized, isFalse);
      }
    },
  );
  test('the earliest reply is first even when it is a message', () {
    final inbox = DiplomacyNoticeInbox();
    final session = Object();
    inbox.observe(
      _player(messageExpiry: 7, turn: 6),
      session: session,
      enabled: true,
    );
    expect(inbox.current!.key, ('message', 'message-1'));
    inbox.minimized = true;
    inbox.observe(
      _player(messageExpiry: 7, turn: 7),
      session: session,
      enabled: true,
    );
    expect(inbox.count, 1);
    expect(inbox.current!.key, ('proposal', 'proposal-1'));
    expect(inbox.minimized, isFalse);
  });
  test('an unknown turn keeps recipient and response checks in force', () {
    final view = testDiplomacyView();
    final proposal = view.proposals.single;
    final message = view.messages.single;
    expect(proposal.canReply('player-1', null), isTrue);
    expect(message.canReply('player-1', null), isTrue);
    expect(proposal.canReply('player-2', null), isFalse);
    expect(message.canReply('player-2', null), isFalse);
    final answered = _player(response: DiplomaticMessageResponseView.neutral);
    expect(
      answered.diplomacy.messages.single.canReply('player-1', null),
      isFalse,
    );
  });
  test(
    'recipient, session, rewind and read-only boundaries reset notifications',
    () {
      final inbox = DiplomacyNoticeInbox();
      final session = Object();
      inbox.observe(_player(revision: 2), session: session, enabled: true);
      inbox.dismiss();
      inbox.dismiss();
      inbox.observe(_player(revision: 3), session: session, enabled: true);
      expect(inbox.count, 0);
      inbox.observe(
        _player(actor: 'player-2', revision: 3),
        session: session,
        enabled: true,
      );
      expect(inbox.count, 0);
      inbox.observe(_player(revision: 4), session: session, enabled: true);
      expect(inbox.count, 2);
      inbox.dismiss();
      inbox.dismiss();
      inbox.observe(_player(revision: 1), session: session, enabled: true);
      expect(inbox.count, 2);
      inbox.observe(_player(revision: 1), session: Object(), enabled: true);
      expect(inbox.count, 2);
      inbox.observe(_player(revision: 1), session: session, enabled: false);
      expect(inbox.current, isNull);
    },
  );
}

PlayerMapView _player({
  String actor = 'player-1',
  int revision = 0,
  int turn = 7,
  int? messageExpiry,
  bool available = true,
  DiplomaticMessageResponseView? response,
}) {
  final source = testDiplomacyView();
  final message = source.messages.single;
  return PlayerMapView.preview(
    actorPlayerId: actor,
    stamp: testSessionStamp(revision: revision),
    turn: turn,
    units: [],
    pendingAction: null,
    diplomacy: DiplomacyView(
      relations: source.relations,
      proposals: source.proposals,
      resourceTradeAgreements: [],
      messages: [
        DiplomaticMessageView(
          id: message.id,
          fromPlayerId: message.fromPlayerId,
          toPlayerId: message.toPlayerId,
          topic: message.topic,
          category: message.category,
          createdTurn: message.createdTurn,
          expiresOnTurn: messageExpiry ?? message.expiresOnTurn,
          response: response,
          awaitingResponse: available,
          respondedTurn: response == null ? null : turn,
          relationScoreDelta: 0,
          relationScoreAfter: response == null ? null : 12,
          promiseDueTurn: null,
          promiseBroken: false,
        ),
      ],
    ),
  );
}
