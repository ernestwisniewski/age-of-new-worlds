import 'diplomacy_view.dart';

typedef DiplomacyEventIdentityView = ({
  String key,
  int observedTurn,
  String counterpartPlayerId,
});

/// Presentation facts copied from accepted recipient evidence, never a source
/// for commands, relationship scores or contact discovery.
sealed class DiplomacyEventView {
  const DiplomacyEventView(this.identity);
  final DiplomacyEventIdentityView identity;
}

final class DiplomaticContactMetView extends DiplomacyEventView {
  const DiplomaticContactMetView(super.identity);
}

final class DiplomaticProposalAnsweredView extends DiplomacyEventView {
  const DiplomaticProposalAnsweredView(
    super.identity, {
    required this.kind,
    required this.accepted,
  });
  final DiplomaticProposalKindView kind;
  final bool accepted;
}

final class DiplomaticProposalExpiredView extends DiplomacyEventView {
  const DiplomaticProposalExpiredView(super.identity, {required this.kind});
  final DiplomaticProposalKindView kind;
}

final class DiplomaticMessageAnsweredView extends DiplomacyEventView {
  const DiplomaticMessageAnsweredView(
    super.identity, {
    required this.topic,
    required this.response,
    required this.delta,
    required this.scoreAfter,
    required this.promiseDueTurn,
  });
  final DiplomaticMessageTopicView topic;
  final DiplomaticMessageResponseView response;
  final int delta;
  final int scoreAfter;
  final int? promiseDueTurn;
}

final class DiplomaticPromiseBrokenView extends DiplomacyEventView {
  const DiplomaticPromiseBrokenView(
    super.identity, {
    required this.delta,
    required this.scoreAfter,
  });
  final int delta;
  final int scoreAfter;
}

final class DiplomaticRelationChangedView extends DiplomacyEventView {
  const DiplomaticRelationChangedView(
    super.identity, {
    required this.oldStatus,
    required this.newStatus,
    required this.reason,
    required this.expiresOnTurn,
  });
  final DiplomaticRelationStatusView oldStatus;
  final DiplomaticRelationStatusView newStatus;
  final DiplomaticRelationChangeReasonView reason;
  final int? expiresOnTurn;
}
