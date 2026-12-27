part of 'diplomacy_notice_panel.dart';

final class _NoticeBody extends StatelessWidget {
  const _NoticeBody({
    required this.notice,
    required this.country,
    required this.currentTurn,
    required this.relation,
  });

  final DiplomacyNoticeView notice;
  final String? country;
  final int currentTurn;
  final DiplomaticRelationView? relation;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    if (notice case DiplomaticEventNoticeView(:final event)) {
      return _news([
        ..._eventDetails(event, copy, l10n),
        l10n.diplomacyObservedTurn(event.identity.observedTurn),
      ]);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.sm,
        children: [
          if (notice case DiplomaticProposalNoticeView(:final proposal)) ...[
            _terms(
              copy,
              l10n.diplomacyProposalOffer(proposal.kind.name),
              proposal.expiresOnTurn,
            ),
            Text(
              copy.payment(proposal.goldPayment, incoming: true),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: AonwColorTokens.brandLight,
              ),
            ),
          ],
          if (notice case DiplomaticMessageNoticeView(:final message)) ...[
            _terms(copy, copy.name(message.category), message.expiresOnTurn),
            Text(
              l10n.diplomacyDispatchBody(message.topic.name),
              style: AonwTextStyles.bodyStrong.copyWith(height: 1.35),
            ),
          ],
        ],
      ),
    );
  }

  Widget _terms(DiplomacyCopy copy, String title, int expiry) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AonwSpacing.xs,
    children: [
      Wrap(
        spacing: AonwSpacing.md,
        runSpacing: AonwSpacing.xs,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(title, style: AonwTextStyles.bodyStrong),
          Text(
            copy.expires(expiry, currentTurn: currentTurn),
            style: AonwTextStyles.bodySmall.copyWith(
              color: expiry == currentTurn + 1
                  ? AonwColorTokens.warning
                  : AonwColorTokens.textSecondary,
            ),
          ),
        ],
      ),
      if (relation case final contact?)
        Text(
          '${copy.name(contact.status)} · ${copy.score(contact.relationScore)}',
          style: AonwTextStyles.bodySmall,
        ),
    ],
  );

  Widget _news(List<String> lines) {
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
