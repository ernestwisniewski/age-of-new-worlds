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
      // Current turn is deliberately after the visible expiry. The client copies
      // the authoritative availability flag instead of implementing the rule.
      inbox.observe(
        _player(revision: 3, turn: 50),
        session: session,
        enabled: true,
      );
      expect(inbox.current!.key, ('message', 'message-1'));
    },
  );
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
  bool available = true,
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
          expiresOnTurn: message.expiresOnTurn,
          response: null,
          awaitingResponse: available,
          respondedTurn: null,
          relationScoreDelta: 0,
          relationScoreAfter: null,
          promiseDueTurn: null,
          promiseBroken: false,
        ),
      ],
    ),
  );
}
