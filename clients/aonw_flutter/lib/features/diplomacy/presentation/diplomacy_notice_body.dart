part of 'diplomacy_notice_panel.dart';

final class _NoticeBody extends StatelessWidget {
  const _NoticeBody({required this.notice, required this.country});

  final DiplomacyNoticeView notice;
  final String? country;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    final lines = switch (notice) {
      DiplomaticEventNoticeView(:final event) => [
        ..._eventDetails(event, copy, l10n),
        l10n.diplomacyObservedTurn(event.identity.observedTurn),
      ],
      DiplomaticProposalNoticeView(:final proposal) => [
        l10n.diplomacyProposalOffer(proposal.kind.name),
        copy.period(proposal.createdTurn, proposal.expiresOnTurn),
        copy.payment(proposal.goldPayment),
      ],
      DiplomaticMessageNoticeView(:final message) => [
        l10n.diplomacyDispatchBody(message.topic.name),
        copy.name(message.category),
        copy.period(message.createdTurn, message.expiresOnTurn),
        copy.awaitingResponse,
        copy.scoreChange(message.relationScoreDelta),
      ],
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lines.first,
            style: AonwTextStyles.body.copyWith(
              color: AonwColorTokens.textPrimary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final detail in lines.skip(1)) _chip(detail)],
          ),
        ],
      ),
    );
  }

  Widget _chip(String detail) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.chipSurface.withAlpha(210),
      border: Border.all(color: AonwColorTokens.copper.withAlpha(60)),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Text(
        detail,
        style: AonwTextStyles.chipLabel.copyWith(
          color: AonwColorTokens.textPrimary,
        ),
      ),
    ),
  );

  String _contact(AonwLocalizations l10n) => switch (country) {
    final name? => l10n.diplomacyEncounterBody(name),
    null => l10n.diplomacyEventText('contact'),
  };

  List<String> _eventDetails(
    DiplomacyEventView event,
    DiplomacyCopy copy,
    AonwLocalizations l10n,
  ) => switch (event) {
    DiplomaticContactMetView() => [_contact(l10n)],
    DiplomaticProposalAnsweredView(:final kind, :final accepted) => [
      copy.name(kind),
      l10n.diplomacyEventText(accepted ? 'accepted' : 'rejected'),
    ],
    DiplomaticProposalExpiredView(:final kind) => [
      copy.name(kind),
      l10n.diplomacyEventText('expired'),
    ],
    DiplomaticMessageAnsweredView(
      :final topic,
      :final response,
      :final delta,
      :final scoreAfter,
      :final promiseDueTurn,
    ) =>
      [
        copy.name(topic),
        copy.name(response),
        copy.scoreChange(delta),
        copy.score(scoreAfter),
        if (promiseDueTurn != null) l10n.diplomacyPromiseDue(promiseDueTurn),
      ],
    DiplomaticPromiseBrokenView(:final delta, :final scoreAfter) => [
      l10n.diplomacyEventText('promiseBroken'),
      copy.scoreChange(delta),
      copy.score(scoreAfter),
    ],
    DiplomaticRelationChangedView(
      :final oldStatus,
      :final newStatus,
      :final reason,
      :final expiresOnTurn,
    ) =>
      [
        '${copy.name(oldStatus)} → ${copy.name(newStatus)}',
        copy.name(reason),
        if (expiresOnTurn != null) copy.expires(expiresOnTurn),
      ],
  };
}
