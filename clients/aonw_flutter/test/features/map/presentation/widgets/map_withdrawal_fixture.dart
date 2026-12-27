import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

import '../../../../support/map_target_feedback_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';

PlayerMapView promisedWithdrawal(PlayerMapView source, {int due = 9}) {
  const sender = MatchParticipantView(
    id: 'other',
    name: 'Alex',
    colorValue: 0xff34639b,
    country: MatchParticipantCountryView.germany,
    kind: MatchParticipantKindView.human,
  );
  // The reply window closed on turn seven, before the current preview.
  final player = PlayerMapView.preview(
    actorPlayerId: source.actorPlayerId,
    stamp: source.stamp,
    turn: 8,
    pendingAction: null,
    units: source.units,
    cities: [
      ...source.cities,
      testCityView(
        id: 'foreign-city',
        name: 'Berlin',
        ownerPlayerId: 'other',
        owned: false,
        center: (col: 3, row: 1),
      ),
    ],
    diplomacy: DiplomacyView(
      relations: const [
        DiplomaticRelationView(
          counterpartPlayerId: 'other',
          status: DiplomaticRelationStatusView.neutral,
          relationScore: 12,
          statusExpiresOnTurn: null,
          lastChangedTurn: 6,
          lastChangeReason: DiplomaticRelationChangeReasonView.messageResponse,
        ),
      ],
      proposals: const [],
      resourceTradeAgreements: const [],
      messages: [
        DiplomaticMessageView(
          id: 'withdrawal',
          fromPlayerId: sender.id,
          toPlayerId: source.actorPlayerId,
          topic: DiplomaticMessageTopicView.troopsNearCities,
          category: DiplomaticMessageCategoryView.warning,
          createdTurn: 4,
          expiresOnTurn: 7,
          response: DiplomaticMessageResponseView.conciliatory,
          awaitingResponse: false,
          respondedTurn: 6,
          relationScoreDelta: 12,
          relationScoreAfter: 12,
          promiseDueTurn: due,
          promiseBroken: false,
        ),
      ],
    ),
  );
  return targetFeedbackPlayer(
    player,
    participants: [...player.participants, sender],
  );
}
