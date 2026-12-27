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
    final news = notice is DiplomaticEventNoticeView;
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
        child: news
            ? Wrap(
                spacing: encounter ? 10 : 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: encounter
                    ? WrapAlignment.spaceBetween
                    : WrapAlignment.end,
                children: [
                  if (encounter) _optOut(context),
                  FilledButton(
                    key: const ValueKey('dismiss-diplomacy-notice'),
                    onPressed: enabled ? onDismiss : null,
                    child: Text(context.aonwL10n.diplomacyNoticeOk),
                  ),
                ],
              )
            : _NoticeDecision(
                notice: notice,
                enabled: enabled,
                onAction: onAction,
                onDismiss: onDismiss,
              ),
      ),
    );
  }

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
