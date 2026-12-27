part of 'diplomacy_notice_panel.dart';

/// Keep the consequence with its action, including when large text wraps.
final class _NoticeDecision extends StatelessWidget {
  const _NoticeDecision({
    required this.notice,
    required this.enabled,
    required this.onAction,
    required this.onDismiss,
  });

  final DiplomacyNoticeView notice;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        if (notice case DiplomaticProposalNoticeView(:final proposal))
          for (final accept in [true, false]) _proposal(copy, proposal, accept),
        if (notice case DiplomaticMessageNoticeView(:final message))
          for (final response in DiplomaticMessageResponseView.values)
            _response(copy, message, response),
        Row(
          children: [
            const SizedBox(width: AonwSpacing.sm),
            Expanded(
              child: Text(
                l10n.diplomacyReplyEffect('later'),
                style: AonwTextStyles.bodySmall,
              ),
            ),
            const SizedBox(width: AonwSpacing.sm),
            TextButton(
              key: const ValueKey('dismiss-diplomacy-notice'),
              onPressed: enabled ? onDismiss : null,
              child: Text(l10n.diplomacyNoticeText('later')),
            ),
          ],
        ),
      ],
    );
  }

  Widget _proposal(
    DiplomacyCopy copy,
    DiplomaticProposalView proposal,
    bool accept,
  ) {
    final key = ValueKey((
      accept ? 'accept-proposal' : 'reject-proposal',
      proposal.id,
    ));
    void respond() => onAction(
      RespondDiplomaticProposalActionView(
        proposalId: proposal.id,
        accepted: accept,
      ),
    );
    final content = _label(
      icon: accept ? Icons.check_rounded : Icons.close_rounded,
      title: accept ? copy.accept : copy.reject,
      detail: copy.proposalEffect(proposal.kind, accept: accept),
      filled: accept,
    );
    return accept
        ? FilledButton(
            key: key,
            onPressed: enabled ? respond : null,
            child: content,
          )
        : OutlinedButton(
            key: key,
            onPressed: enabled ? respond : null,
            child: content,
          );
  }

  Widget _response(
    DiplomacyCopy copy,
    DiplomaticMessageView message,
    DiplomaticMessageResponseView response,
  ) {
    final (icon, color) = switch (response) {
      DiplomaticMessageResponseView.conciliatory => (
        Icons.keyboard_double_arrow_up,
        AonwColorTokens.successLight,
      ),
      DiplomaticMessageResponseView.neutral => (
        Icons.keyboard_arrow_up,
        AonwColorTokens.successLight,
      ),
      DiplomaticMessageResponseView.evasive => (
        Icons.keyboard_arrow_down,
        AonwColorTokens.warning,
      ),
      DiplomaticMessageResponseView.aggressive => (
        Icons.keyboard_double_arrow_down,
        AonwColorTokens.warning,
      ),
    };
    return OutlinedButton(
      key: ValueKey(('respond-message', message.id, response.name)),
      onPressed: enabled
          ? () => onAction(
              RespondDiplomaticMessageActionView(
                messageId: message.id,
                response: response,
              ),
            )
          : null,
      child: _label(
        icon: icon,
        color: color,
        title: copy.name(response),
        detail: copy.responseEffect(response),
        warning: response == DiplomaticMessageResponseView.conciliatory
            ? copy.withdrawalWarning(message.topic)
            : null,
      ),
    );
  }

  Widget _label({
    required IconData icon,
    required String title,
    required String detail,
    bool filled = false,
    Color? color,
    String? warning,
  }) => Row(
    children: [
      Icon(icon, size: 20, color: enabled ? color : null),
      const SizedBox(width: AonwSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.xs,
          children: [
            Text(title),
            Text(
              detail,
              style: TextStyle(
                color: filled || !enabled ? null : AonwColorTokens.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (warning != null)
              Text(
                warning,
                style: AonwTextStyles.bodySmall.copyWith(
                  color: AonwColorTokens.warning,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
