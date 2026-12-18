part of 'map_hint_menu.dart';

final class _HintPanel extends StatelessWidget {
  const _HintPanel({
    required this.entries,
    required this.automation,
    required this.mode,
    required this.close,
    super.key,
  });

  final List<AonwHudHint> entries;
  final ClientSettingsController? automation;
  final _ModeHint? mode;
  final VoidCallback close;

  @override
  Widget build(BuildContext context) {
    final text = context.aonwL10n;
    final settings = automation;
    final heading =
        mode?.title ??
        (settings == null ? text.helpPopupsTitle : text.autoTurnHintTitle);
    return Material(
      color: Colors.transparent,
      child: Container(
        key: const ValueKey('map-hint-panel'),
        decoration: BoxDecoration(
          color: AonwColorTokens.background.withAlpha(235),
          borderRadius: BorderRadius.circular(AonwRadii.panel),
          border: Border.all(color: AonwColorTokens.brand.withAlpha(95)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x99000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AonwModalHeading(
                label: heading.toUpperCase(),
                accent: AonwColorTokens.brand,
                wrap: true,
              ),
              const SizedBox(height: 10),
              if (settings != null)
                _automation(context, settings)
              else if (mode case final hint?) ...[
                Text(hint.body, style: AonwTextStyles.body),
                TextButton(
                  autofocus: true,
                  onPressed: close,
                  child: Text(
                    MaterialLocalizations.of(context).closeButtonLabel,
                  ),
                ),
              ] else
                for (final item in entries) ...[
                  if (item != entries.first) const SizedBox(height: 8),
                  _row(item),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(AonwHudHint item) => Material(
    color: AonwColorTokens.surface.withAlpha(150),
    borderRadius: BorderRadius.circular(AonwRadii.panel),
    child: InkWell(
      key: ValueKey(('map-hint', item.id)),
      autofocus: item == entries.first,
      borderRadius: BorderRadius.circular(AonwRadii.panel),
      onTap: () {
        close();
        item.restore();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        child: Row(
          children: [
            AonwToolbarIcon(
              item.icon,
              size: 17,
              color: AonwColorTokens.brandLight,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AonwTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AonwColorTokens.textPrimary,
                    ),
                  ),
                  if (item.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: AonwTextStyles.bodySmall.copyWith(fontSize: 10),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _automation(
    BuildContext context,
    ClientSettingsController controller,
  ) {
    final text = context.aonwL10n;
    final enabled = controller.settings.automation.endTurn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text.autoTurnHintBody, style: AonwTextStyles.body),
        const SizedBox(height: 12),
        Text(
          enabled ? text.autoTurnHintStatusOn : text.autoTurnHintStatusOff,
          style: AonwTextStyles.bodyStrong,
        ),
        const SizedBox(height: 12),
        Wrap(
          children: [
            TextButton(
              autofocus: true,
              onPressed: close,
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
            FilledButton(
              key: const ValueKey('toggle-automatic-end-turn'),
              onPressed: () {
                final current = controller.settings;
                controller.update(
                  current.copyWith(
                    automation: current.automation.copyWith(
                      endTurn: !current.automation.endTurn,
                    ),
                  ),
                );
                close();
              },
              child: Text(
                enabled
                    ? text.autoTurnHintDisableAction
                    : text.autoTurnHintEnableAction,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
