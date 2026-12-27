import 'package:aonw_flutter/features/diplomacy/application/diplomacy_history_state.dart';
import 'package:aonw_flutter/features/diplomacy/application/resource_trade_offers_state.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_history_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/resource_trade_offers_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

DiplomacyView testDiplomacyView({
  DiplomaticRelationStatusView status = DiplomaticRelationStatusView.truce,
}) => DiplomacyView(
  relations: [
    DiplomaticRelationView(
      counterpartPlayerId: 'player-2',
      status: status,
      relationScore: 12,
      statusExpiresOnTurn: status == DiplomaticRelationStatusView.truce
          ? 8
          : null,
      lastChangedTurn: 4,
      lastChangeReason: DiplomaticRelationChangeReasonView.proposalAccepted,
    ),
  ],
  proposals: const [
    DiplomaticProposalView(
      id: 'proposal-1',
      fromPlayerId: 'player-2',
      toPlayerId: 'player-1',
      kind: DiplomaticProposalKindView.truce,
      createdTurn: 4,
      expiresOnTurn: 8,
      goldPayment: 7,
    ),
  ],
  messages: const [
    DiplomaticMessageView(
      id: 'message-1',
      fromPlayerId: 'player-2',
      toPlayerId: 'player-1',
      topic: DiplomaticMessageTopicView.avoidEscalation,
      category: DiplomaticMessageCategoryView.cooperation,
      createdTurn: 4,
      expiresOnTurn: 8,
      response: null,
      awaitingResponse: true,
      respondedTurn: null,
      relationScoreDelta: 0,
      relationScoreAfter: null,
      promiseDueTurn: null,
      promiseBroken: false,
    ),
  ],
  resourceTradeAgreements: const [
    ResourceTradeAgreementView(
      id: 'trade-1',
      exporterPlayerId: 'player-2',
      importerPlayerId: 'player-1',
      resource: MapResource.marble,
      goldPerTurn: 3,
      remainingTurns: 5,
      amountPerTurn: 1,
      exchangeGroupId: null,
    ),
  ],
);

Future<void> reviewAndConfirmWar(
  WidgetTester tester,
  List<DiplomacyActionView> actions, {
  String name = 'Undisclosed participant',
}) async {
  final menu = find.byKey(const ValueKey('diplomacy-action'));
  await tester.ensureVisible(menu);
  await tester.pump();
  await tester.tap(menu);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.text('Declare war').last);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
  final confirm = find.byKey(const ValueKey('confirm-diplomacy-war'));
  expect(confirm, findsNothing);
  await tester.ensureVisible(submit);
  await tester.pump();
  expect(submit.hitTestable(), findsOneWidget);
  await tester.tap(submit);
  await tester.pump();
  expect(actions, isEmpty);
  expect(find.text('Declare war on $name?'), findsOneWidget);
  await tester.ensureVisible(confirm);
  await tester.pump();
  expect(confirm.hitTestable(), findsOneWidget);
  expect(find.textContaining('player-'), findsNothing);
  await tester.tap(confirm);
}

DiplomacyHistoryState testDiplomacyHistory() => DiplomacyHistoryState(
  counterpartPlayerId: 'player-2',
  view: DiplomacyHistoryView(
    stamp: testSessionStamp(),
    counterpartPlayerId: 'player-2',
    currentTurn: 7,
    currentScore: 12,
    earlierCursor: 128,
    points: [
      for (final (turn, score, reason) in [
        (1, -40, DiplomaticScoreChangeReasonView.declarationOfWar),
        (2, -24, DiplomaticScoreChangeReasonView.proposalAccepted),
        (4, 8, DiplomaticScoreChangeReasonView.goldGift),
        (7, 12, DiplomaticScoreChangeReasonView.messageResponse),
      ])
        DiplomacyHistoryPointView(
          turn: turn,
          delta: 4,
          scoreAfter: score,
          reason: reason,
        ),
    ],
  ),
);

ResourceTradeOffersState testResourceTradeOffers({
  bool blockedByWar = false,
  bool empty = false,
}) => ResourceTradeOffersState(
  counterpartPlayerId: 'player-2',
  view: ResourceTradeOffersView(
    stamp: testSessionStamp(),
    counterpartPlayerId: 'player-2',
    blockedByWar: blockedByWar,
    maximumGoldPerTurn: blockedByWar ? null : 19,
    purchases: blockedByWar || empty
        ? []
        : [MapResource.iron, MapResource.marble],
    exchanges: blockedByWar || empty
        ? []
        : [
            const ResourceExchangeOfferView(
              offeredResource: MapResource.iron,
              requestedResource: MapResource.marble,
            ),
          ],
  ),
);
