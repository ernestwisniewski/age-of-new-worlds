part of 'diplomacy_overlay.dart';

final class _RelationCard extends StatelessWidget {
  const _RelationCard({required this.relation, required this.currentTurn});

  final DiplomaticRelationView relation;
  final int? currentTurn;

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
              child: Wrap(
                spacing: AonwSpacing.sm,
                runSpacing: AonwSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    copy.name(relation.status),
                    style: AonwTextStyles.bodyStrong,
                  ),
                  if (relation.statusExpiresOnTurn case final expiry?)
                    Text(
                      copy.expires(expiry, currentTurn: currentTurn),
                      style: AonwTextStyles.bodySmall,
                    ),
                ],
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
      ],
    );
  }
}

Color _statusColor(DiplomaticRelationStatusView status) => switch (status) {
  DiplomaticRelationStatusView.friendly => AonwColorTokens.success,
  DiplomaticRelationStatusView.hostile => AonwColorTokens.warning,
  DiplomaticRelationStatusView.truce => AonwColorTokens.info,
  DiplomaticRelationStatusView.war => AonwColorTokens.danger,
  DiplomaticRelationStatusView.neutral => AonwColorTokens.textTertiary,
};

final class DiplomacyProposalCard extends StatelessWidget {
  const DiplomacyProposalCard({
    required this.actorPlayerId,
    required this.playerNames,
    required this.proposal,
    this.currentTurn,
    required this.enabled,
    required this.onAction,
    super.key,
  });

  final String actorPlayerId;
  final Map<String, String> playerNames;
  final DiplomaticProposalView proposal;
  final int? currentTurn;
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
          _dispatchHeader(
            copy.name(proposal.kind),
            copy.participant(proposal.fromPlayerId, playerNames),
            copy.participant(proposal.toPlayerId, playerNames),
          ),
          Text(
            currentTurn == null
                ? copy.period(proposal.createdTurn, proposal.expiresOnTurn)
                : copy.expires(
                    proposal.expiresOnTurn,
                    currentTurn: currentTurn,
                  ),
            style: AonwTextStyles.bodySmall,
          ),
          Text(
            copy.payment(proposal.goldPayment, incoming: incoming),
            style: AonwTextStyles.bodyStrong.copyWith(
              color: AonwColorTokens.brandLight,
            ),
          ),
          if (proposal.canReply(actorPlayerId, currentTurn)) _responses(copy),
        ],
      ),
    );
  }

  Widget _responses(DiplomacyCopy copy) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.sm,
    children: [
      Tooltip(
        message: copy.proposalEffect(proposal.kind, accept: true),
        child: FilledButton(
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
      ),
      Tooltip(
        message: copy.proposalEffect(proposal.kind, accept: false),
        child: OutlinedButton(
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
      ),
    ],
  );
}

Widget _dispatchHeader(String title, String from, String to) => SizedBox(
  width: double.infinity,
  child: Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.xs,
    children: [
      Text(title, style: AonwTextStyles.bodyStrong),
      Text('$from → $to', style: AonwTextStyles.bodySmall),
    ],
  ),
);

final class DiplomacyMessageCard extends StatelessWidget {
  const DiplomacyMessageCard({
    required this.actorPlayerId,
    required this.playerNames,
    required this.message,
    this.currentTurn,
    required this.enabled,
    required this.onAction,
    super.key,
  });

  final String actorPlayerId;
  final Map<String, String> playerNames;
  final DiplomaticMessageView message;
  final int? currentTurn;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final incoming = message.canReply(actorPlayerId, currentTurn);
    return Padding(
      key: ValueKey(('diplomatic-message', message.id)),
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.sm,
        children: [
          _dispatchHeader(
            '${copy.name(message.topic)} · ${copy.name(message.category)}',
            copy.participant(message.fromPlayerId, playerNames),
            copy.participant(message.toPlayerId, playerNames),
          ),
          Text(
            incoming && currentTurn != null
                ? copy.expires(message.expiresOnTurn, currentTurn: currentTurn)
                : copy.period(message.createdTurn, message.expiresOnTurn),
            style: AonwTextStyles.bodySmall,
          ),
          Text(
            _status(copy),
            style: incoming
                ? AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.brandLight,
                  )
                : AonwTextStyles.body,
          ),
          if (message.promiseBroken)
            Text(
              context.aonwL10n.diplomacyEventText('promiseBroken'),
              style: AonwTextStyles.bodyStrong,
            )
          else if (message.promiseDueTurn case final due?)
            Text(
              context.aonwL10n.diplomacyPromiseDue(due),
              style: AonwTextStyles.bodySmall,
            ),
          if (incoming) ...[
            if (copy.withdrawalWarning(message.topic) case final warning?)
              Text(
                warning,
                style: AonwTextStyles.body.copyWith(
                  color: AonwColorTokens.warning,
                ),
              ),
            _responses(copy),
          ],
        ],
      ),
    );
  }

  Widget _responses(DiplomacyCopy copy) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.sm,
    children: [
      for (final response in DiplomaticMessageResponseView.values)
        Tooltip(
          message: copy.responseEffect(response),
          child: OutlinedButton(
            key: ValueKey(('respond-message', message.id, response.name)),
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
        ),
    ],
  );

  bool get _awaiting =>
      message.awaitingResponse &&
      message.response == null &&
      (currentTurn == null || currentTurn! < message.expiresOnTurn);

  String _status(DiplomacyCopy copy) {
    final response = message.response;
    if (response == null) {
      return _awaiting ? copy.awaitingResponse : copy.responseExpired;
    }
    return '${copy.name(response)} · ${copy.scoreChange(message.relationScoreDelta)}';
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
