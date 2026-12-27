import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

import '../../../../support/map_target_feedback_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';

// From the stack at (1, 1), only the first step clears Berlin's two rings.
const withdrawalTiles = [
  ReachableTileView(
    coordinate: (col: 0, row: 1),
    costUnits: 4,
    exhaustsMovement: false,
  ),
  ReachableTileView(
    coordinate: (col: 1, row: 0),
    costUnits: 4,
    exhaustsMovement: false,
  ),
];

PlayerMapView promisedWithdrawal(
  PlayerMapView source, {
  int due = 9,
  String partner = 'other',
  MapHexCoordinate center = (col: 3, row: 1),
  DiplomaticRelationStatusView status = DiplomaticRelationStatusView.neutral,
  bool broken = false,
}) {
  final sender = MatchParticipantView(
    id: partner,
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
        id: '$partner-city',
        name: partner == 'other' ? 'Berlin' : 'Vienna',
        ownerPlayerId: partner,
        owned: false,
        center: center,
      ),
    ],
    diplomacy: DiplomacyView(
      relations: [
        ...source.diplomacy.relations,
        DiplomaticRelationView(
          counterpartPlayerId: partner,
          status: status,
          relationScore: 12,
          statusExpiresOnTurn: null,
          lastChangedTurn: 6,
          lastChangeReason: DiplomaticRelationChangeReasonView.messageResponse,
        ),
      ],
      proposals: const [],
      resourceTradeAgreements: const [],
      messages: [
        ...source.diplomacy.messages,
        DiplomaticMessageView(
          id: 'withdrawal-$partner',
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
          promiseBroken: broken,
        ),
      ],
    ),
  );
  return targetFeedbackPlayer(
    player,
    participants: [...source.participants, sender],
  );
}
