import 'diplomacy_event_view.dart';
import 'diplomacy_view.dart';

sealed class DiplomacyNoticeView {
  const DiplomacyNoticeView();
  (String, String) get key;
  String get counterpartPlayerId;

  // An ID can be reused after a rewind. Only keep the dialog and its local
  // acknowledgement when the decision is still about the same terms.
  Object get identity => switch (this) {
    DiplomaticProposalNoticeView(:final proposal) => (
      key,
      counterpartPlayerId,
      proposal.createdTurn,
      proposal.expiresOnTurn,
      proposal.kind,
      proposal.goldPayment,
    ),
    DiplomaticMessageNoticeView(:final message) => (
      key,
      counterpartPlayerId,
      message.createdTurn,
      message.expiresOnTurn,
      message.topic,
      message.category,
    ),
    DiplomaticEventNoticeView() => key,
  };

  bool get isEncounter => switch (this) {
    DiplomaticEventNoticeView(event: DiplomaticContactMetView()) => true,
    _ => false,
  };
}

final class DiplomaticProposalNoticeView extends DiplomacyNoticeView {
  const DiplomaticProposalNoticeView(this.proposal);
  final DiplomaticProposalView proposal;
  @override
  (String, String) get key => ('proposal', proposal.id);
  @override
  String get counterpartPlayerId => proposal.fromPlayerId;
}

final class DiplomaticMessageNoticeView extends DiplomacyNoticeView {
  const DiplomaticMessageNoticeView(this.message);
  final DiplomaticMessageView message;
  @override
  (String, String) get key => ('message', message.id);
  @override
  String get counterpartPlayerId => message.fromPlayerId;
}

final class DiplomaticEventNoticeView extends DiplomacyNoticeView {
  const DiplomaticEventNoticeView(this.event);
  final DiplomacyEventView event;
  @override
  (String, String) get key => ('event', event.identity.key);
  @override
  String get counterpartPlayerId => event.identity.counterpartPlayerId;
}
