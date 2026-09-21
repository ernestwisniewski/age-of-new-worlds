import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';

DiplomacyView testDiplomacyView() => DiplomacyView(
  relations: const [
    DiplomaticRelationView(
      counterpartPlayerId: 'player-2',
      status: DiplomaticRelationStatusView.truce,
      relationScore: 12,
      statusExpiresOnTurn: 8,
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
