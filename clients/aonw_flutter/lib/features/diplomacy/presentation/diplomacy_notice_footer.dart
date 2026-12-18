part of 'diplomacy_notice_panel.dart';

final class _NoticeFooter extends StatelessWidget {
  const _NoticeFooter({
    required this.notice,
    required this.enabled,
    required this.onAction,
    required this.onDismiss,
    required this.hideEncounters,
    required this.onHideEncounters,
  });

  final DiplomacyNoticeView notice;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;
  final VoidCallback onDismiss;
  final bool hideEncounters;
  final ValueChanged<bool> onHideEncounters;

  @override
  Widget build(BuildContext context) {
    final encounter = notice.isEncounter;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AonwColorTokens.surface.withAlpha(170),
        border: Border(
          top: BorderSide(color: AonwColorTokens.copper.withAlpha(110)),
        ),
      ),
      child: Padding(
        padding: encounter
            ? const EdgeInsets.fromLTRB(12, 8, 12, 10)
            : const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: FilledButtonTheme(
          data: const FilledButtonThemeData(),
          child: Wrap(
            spacing: encounter ? 10 : 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: encounter
                ? WrapAlignment.spaceBetween
                : WrapAlignment.end,
            children: _actions(context),
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    const dismissKey = ValueKey('dismiss-diplomacy-notice');
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    if (notice is DiplomaticEventNoticeView) {
      return [
        if (notice.isEncounter) _optOut(context),
        _button(dismissKey, l10n.diplomacyNoticeOk, onDismiss),
      ];
    }
    return [
      TextButton(
        key: dismissKey,
        onPressed: enabled ? onDismiss : null,
        child: Text(l10n.diplomacyNoticeText('later')),
      ),
      if (notice case DiplomaticProposalNoticeView(:final proposal))
        ..._proposalActions(copy, proposal),
      if (notice case DiplomaticMessageNoticeView(:final message))
        ..._messageActions(copy, message),
    ];
  }

  List<Widget> _proposalActions(
    DiplomacyCopy copy,
    DiplomaticProposalView proposal,
  ) => [
    for (final accept in [false, true])
      _button(
        ValueKey((accept ? 'accept-proposal' : 'reject-proposal', proposal.id)),
        accept ? copy.accept : copy.reject,
        () => onAction(
          RespondDiplomaticProposalActionView(
            proposalId: proposal.id,
            accepted: accept,
          ),
        ),
        danger: !accept,
      ),
  ];

  List<Widget> _messageActions(
    DiplomacyCopy copy,
    DiplomaticMessageView message,
  ) => [
    for (final response in DiplomaticMessageResponseView.values)
      _button(
        ValueKey(('respond-message', message.id, response.name)),
        copy.name(response),
        () => onAction(
          RespondDiplomaticMessageActionView(
            messageId: message.id,
            response: response,
          ),
        ),
        danger: response == DiplomaticMessageResponseView.aggressive,
      ),
  ];

  Widget _button(
    Key key,
    String label,
    VoidCallback onPressed, {
    bool danger = false,
  }) => FilledButton(
    key: key,
    onPressed: enabled ? onPressed : null,
    style: FilledButton.styleFrom(
      backgroundColor: danger ? AonwColorTokens.danger : AonwColorTokens.brand,
      foregroundColor: AonwColorTokens.background,
      textStyle: AonwTextStyles.actionLabel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AonwRadii.panel),
      ),
    ),
    child: Text(label),
  );

  Widget _optOut(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: enabled ? () => onHideEncounters(!hideEncounters) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              key: const ValueKey('hide-diplomatic-encounters'),
              value: hideEncounters,
              onChanged: enabled
                  ? (value) => onHideEncounters(value ?? false)
                  : null,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                context.aonwL10n.diplomacyHideEncounters,
                style: AonwTextStyles.bodyStrong,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
