part of 'diplomacy_overlay.dart';

final class _RelationCard extends StatelessWidget {
  const _RelationCard({required this.relation});

  final DiplomaticRelationView relation;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    return Column(
      key: ValueKey(('diplomatic-relation', relation.counterpartPlayerId)),
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.sm,
      children: [
        DiplomacySectionHeading(copy.relations),
        Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _statusColor(relation.status),
              ),
              child: const SizedBox.square(dimension: 12),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                copy.name(relation.status),
                style: AonwTextStyles.bodyStrong,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              relation.relationScore.toString(),
              semanticsLabel: copy.score(relation.relationScore),
              style: AonwTextStyles.cardTitle,
            ),
          ],
        ),
        if (relation.statusExpiresOnTurn case final expiry?)
          Text(copy.expires(expiry), style: AonwTextStyles.bodySmall),
      ],
    );
  }

  Color _statusColor(DiplomaticRelationStatusView status) => switch (status) {
    DiplomaticRelationStatusView.friendly => AonwColorTokens.success,
    DiplomaticRelationStatusView.hostile => AonwColorTokens.warning,
    DiplomaticRelationStatusView.truce => AonwColorTokens.info,
    DiplomaticRelationStatusView.war => AonwColorTokens.danger,
    DiplomaticRelationStatusView.neutral => AonwColorTokens.textTertiary,
  };
}

final class DiplomacyProposalCard extends StatelessWidget {
  const DiplomacyProposalCard({
    required this.actorPlayerId,
    required this.playerNames,
    required this.proposal,
    required this.enabled,
    required this.onAction,
    super.key,
  });

  final String actorPlayerId;
  final Map<String, String> playerNames;
  final DiplomaticProposalView proposal;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final incoming = proposal.toPlayerId == actorPlayerId;
    return Padding(
      key: ValueKey(('diplomatic-proposal', proposal.id)),
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.sm,
        children: [
          Text(copy.name(proposal.kind), style: AonwTextStyles.bodyStrong),
          Text(
            '${copy.participant(proposal.fromPlayerId, playerNames)} → ${copy.participant(proposal.toPlayerId, playerNames)}',
          ),
          Text(
            '${copy.period(proposal.createdTurn, proposal.expiresOnTurn)}\n${copy.payment(proposal.goldPayment)}',
          ),
          if (incoming)
            Wrap(
              spacing: AonwSpacing.sm,
              runSpacing: AonwSpacing.sm,
              children: [
                FilledButton(
                  key: ValueKey(('accept-proposal', proposal.id)),
                  onPressed: enabled
                      ? () => onAction(
                          RespondDiplomaticProposalActionView(
                            proposalId: proposal.id,
                            accepted: true,
                          ),
                        )
                      : null,
                  child: Text(copy.accept),
                ),
                OutlinedButton(
                  key: ValueKey(('reject-proposal', proposal.id)),
                  onPressed: enabled
                      ? () => onAction(
                          RespondDiplomaticProposalActionView(
                            proposalId: proposal.id,
                            accepted: false,
                          ),
                        )
                      : null,
                  child: Text(copy.reject),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

final class DiplomacyMessageCard extends StatelessWidget {
  const DiplomacyMessageCard({
    required this.actorPlayerId,
    required this.playerNames,
    required this.message,
    required this.enabled,
    required this.onAction,
    super.key,
  });

  final String actorPlayerId;
  final Map<String, String> playerNames;
  final DiplomaticMessageView message;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final incoming =
        message.toPlayerId == actorPlayerId && message.awaitingResponse;
    return Padding(
      key: ValueKey(('diplomatic-message', message.id)),
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.sm,
        children: [
          Text(
            '${copy.name(message.topic)} · ${copy.name(message.category)}',
            style: AonwTextStyles.bodyStrong,
          ),
          Text(
            '${copy.participant(message.fromPlayerId, playerNames)} → ${copy.participant(message.toPlayerId, playerNames)}',
          ),
          Text(
            '${copy.period(message.createdTurn, message.expiresOnTurn)}\n'
            '${message.response == null ? (message.awaitingResponse ? copy.awaitingResponse : copy.responseExpired) : copy.name(message.response!)} · '
            '${copy.scoreChange(message.relationScoreDelta)}',
          ),
          if (incoming)
            Wrap(
              spacing: AonwSpacing.sm,
              runSpacing: AonwSpacing.sm,
              children: [
                for (final response in DiplomaticMessageResponseView.values)
                  OutlinedButton(
                    key: ValueKey((
                      'respond-message',
                      message.id,
                      response.name,
                    )),
                    onPressed: enabled
                        ? () => onAction(
                            RespondDiplomaticMessageActionView(
                              messageId: message.id,
                              response: response,
                            ),
                          )
                        : null,
                    child: Text(copy.name(response)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

final class _AgreementCard extends StatelessWidget {
  const _AgreementCard({required this.agreement, required this.playerNames});

  final ResourceTradeAgreementView agreement;
  final Map<String, String> playerNames;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    return Padding(
      key: ValueKey(('resource-trade-agreement', agreement.id)),
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          copy.name(agreement.resource),
          style: AonwTextStyles.bodyStrong,
        ),
        subtitle: Text(
          '${copy.participant(agreement.exporterPlayerId, playerNames)} → ${copy.participant(agreement.importerPlayerId, playerNames)}\n'
          '${copy.tradeTerms(agreement.amountPerTurn, agreement.goldPerTurn, agreement.remainingTurns)}',
        ),
      ),
    );
  }
}
