part of 'diplomacy_notice_panel.dart';

final class _NoticeHeader extends StatelessWidget {
  const _NoticeHeader({
    required this.notice,
    required this.name,
    required this.country,
    required this.accent,
    required this.onMinimize,
  });

  final DiplomacyNoticeView notice;
  final String name;
  final String? country;
  final Color accent;
  final VoidCallback? onMinimize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
    child: LayoutBuilder(
      builder: (context, bounds) {
        final minimize = _minimize(context);
        final title = _caption(context);
        if (bounds.maxWidth < 220 ||
            MediaQuery.textScalerOf(context).scale(10) > 15) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [_thumbnail(), minimize],
              ),
              const SizedBox(height: AonwSpacing.sm),
              title,
            ],
          );
        }
        return Row(
          children: [
            _thumbnail(),
            const SizedBox(width: 14),
            Expanded(child: title),
            const SizedBox(width: 8),
            minimize,
          ],
        );
      },
    ),
  );

  bool get _decision => notice is! DiplomaticEventNoticeView;

  Widget _thumbnail() => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.background.withAlpha(185),
      border: Border.all(color: accent.withAlpha(110)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: SizedBox.square(
      dimension: _decision ? 56 : 86,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: accent.withAlpha(52),
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: _decision ? 42 : 54,
            child: Center(
              child: AonwToolbarIcon(
                notice.isEncounter
                    ? AonwToolbarIconData.flag
                    : AonwToolbarIconData.diplomacy,
                size: _decision ? 36 : 46,
                color: accent,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  String _title(AonwLocalizations l10n) => switch (notice) {
    DiplomaticProposalNoticeView() => l10n.diplomacyIncomingProposalTitle,
    DiplomaticMessageNoticeView() => l10n.diplomacyIncomingMessageTitle,
    DiplomaticEventNoticeView() =>
      notice.isEncounter && country != null
          ? country!
          : l10n.diplomacyEventText('title'),
  };

  Widget _caption(BuildContext context) {
    final l10n = context.aonwL10n;
    final wrapName =
        _decision || MediaQuery.textScalerOf(context).scale(10) > 10;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          notice.isEncounter
              ? l10n.diplomacyEncounterEyebrow
              : DiplomacyCopy.of(context).title,
          style: AonwTextStyles.toolbarLabel.copyWith(
            color: AonwColorTokens.brand,
          ),
        ),
        const SizedBox(height: 5),
        AonwModalHeading(
          label: _title(l10n),
          wrap: true,
          accent: _decision || MediaQuery.highContrastOf(context)
              ? AonwColorTokens.brandLight
              : accent,
        ),
        const SizedBox(height: 4),
        Text(
          notice is DiplomaticEventNoticeView
              ? name
              : l10n.diplomacyIncomingFrom(name),
          maxLines: wrapName ? null : 1,
          overflow: wrapName ? null : TextOverflow.ellipsis,
          style: AonwTextStyles.cardMeta,
        ),
      ],
    );
  }

  Widget _minimize(BuildContext context) => IconButton(
    key: const ValueKey('minimize-diplomacy-notice'),
    tooltip: context.aonwL10n.diplomacyNoticeText('minimize'),
    onPressed: onMinimize,
    visualDensity: VisualDensity.compact,
    style: IconButton.styleFrom(
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
      minimumSize: const Size.square(40),
    ),
    icon: const DecoratedBox(
      decoration: BoxDecoration(
        color: AonwColorTokens.brandLight,
        borderRadius: BorderRadius.all(Radius.circular(1)),
      ),
      child: SizedBox(width: 12, height: 1.5),
    ),
  );
}
