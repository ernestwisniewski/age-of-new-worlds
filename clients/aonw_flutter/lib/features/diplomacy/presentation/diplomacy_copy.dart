import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../application/diplomacy_state.dart';
import '../read_model/diplomacy_view.dart';

final class DiplomacyCopy {
  const DiplomacyCopy._(this._l10n);

  factory DiplomacyCopy.of(BuildContext context) =>
      DiplomacyCopy._(context.aonwL10n);

  final AonwLocalizations _l10n;

  String get title => _l10n.diplomacyText('title');
  String get open => _l10n.diplomacyText('open');
  String get close => _l10n.diplomacyText('close');
  String get noContacts => _l10n.diplomacyText('noContacts');
  String get compose => _l10n.diplomacyText('compose');
  String get target => _l10n.diplomacyText('target');
  String get action => _l10n.diplomacyText('action');
  String get send => _l10n.diplomacyText('send');
  String get invalid => _l10n.diplomacyText('invalid');
  String get pending => _l10n.diplomacyText('pending');
  String get relations => _l10n.diplomacyText('relations');
  String get proposals => _l10n.diplomacyText('proposals');
  String get messages => _l10n.diplomacyText('messages');
  String get agreements => _l10n.diplomacyText('agreements');
  String get accept => _l10n.diplomacyText('accept');
  String get reject => _l10n.diplomacyText('reject');
  String get amount => _l10n.diplomacyText('amount');
  String get goldPerTurn => _l10n.diplomacyText('goldPerTurn');
  String get duration => _l10n.diplomacyText('duration');
  String get resource => _l10n.diplomacyText('resource');
  String get offered => _l10n.diplomacyText('offered');
  String get requested => _l10n.diplomacyText('requested');
  String get topic => _l10n.diplomacyText('topic');

  String participant(String id, Map<String, String> names) =>
      names[id] ?? _l10n.undisclosedParticipant;
  String score(int value) => _l10n.diplomacyRelationScore(value);
  String scoreChange(int value) => _l10n.diplomacyScoreChange(value);
  String expires(int turn, {int? currentTurn}) {
    final label = _l10n.diplomacyExpires(turn);
    if (currentTurn == null || currentTurn >= turn) return label;
    return '$label (${_l10n.turnCountLabel(turn - currentTurn)})';
  }

  String period(int created, int expires) =>
      _l10n.diplomacyPeriod(created, expires);
  String payment(int gold, {required bool incoming}) {
    if (gold == 0) return _l10n.diplomacyDirectory('free');
    return incoming
        ? _l10n.diplomacyReceiveGold(gold)
        : _l10n.diplomacyPayGold(gold);
  }

  String proposalEffect(
    DiplomaticProposalKindView kind, {
    required bool accept,
  }) => _l10n.diplomacyReplyEffect(accept ? kind.name : 'decline');

  String responseEffect(DiplomaticMessageResponseView response) =>
      _l10n.diplomacyReplyEffect(response.name);

  // Only these topics attach a withdrawal promise to a conciliatory reply.
  // The actual deadline and score come from the engine after the response.
  String? withdrawalWarning(DiplomaticMessageTopicView topic) =>
      topic.involvesWithdrawal
      ? _l10n.diplomacyReplyEffect('withdrawal')
      : null;

  String tradeFlow(ResourceTradeAgreementView trade, String actorPlayerId) {
    final direction = _l10n.resourceInventoryText(
      trade.importerPlayerId == actorPlayerId
          ? 'importDirection'
          : 'exportDirection',
    );
    final price = trade.exchangeGroupId == null
        ? _l10n.resourceInventoryTradeGold(trade.goldPerTurn)
        : _l10n.resourceInventoryText('barter');
    return _l10n.resourceInventoryTradeFlow(
      direction,
      trade.amountPerTurn,
      _l10n.presentationName(trade.resource.name),
      price,
      trade.remainingTurns,
    );
  }

  String tradeTerms(int amount, int gold, int turns) =>
      _l10n.diplomacyTradeTerms(amount, gold, turns);
  String get responseExpired => _l10n.diplomacyNoticeText('expired');
  String get awaitingResponse => _l10n.diplomacyAwaitingResponse;

  String name(Enum value) => switch (value) {
    DiplomaticMessageResponseView.neutral => _l10n.diplomacyNeutralReply,
    DiplomaticProposalKindView() => _l10n.diplomaticProposalName(value.name),
    DiplomaticRelationChangeReasonView.truceExpired => _l10n.diplomacyEventText(
      'truceExpired',
    ),
    DiplomaticRelationChangeReasonView() => _l10n.diplomacyScoreReason(
      value.name,
    ),
    _ => _l10n.presentationName(value.name),
  };

  String failure(DiplomacyFailureView failure) {
    final key = failure.rejectionCode?.name ?? failure.code.name;
    return _l10n.diplomacyFailure(key);
  }
}
