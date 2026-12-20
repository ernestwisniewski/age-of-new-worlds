part of 'map_hint_menu.dart';

final class _HintPanel extends StatelessWidget {
  const _HintPanel({required this.entries, required this.close});

  final List<AonwHudHint> entries;
  final VoidCallback close;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        key: const ValueKey('map-hint-panel'),
        decoration: BoxDecoration(
          color: AonwColorTokens.background.withAlpha(235),
          borderRadius: BorderRadius.circular(AonwRadii.panel),
          border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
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
                label: context.aonwL10n.helpPopupsTitle.toUpperCase(),
                compact: true,
                accent: AonwColorTokens.brand,
                wrap: true,
              ),
              const SizedBox(height: 10),
              for (final item in entries) ...[
                if (item != entries.first) const SizedBox(height: 8),
                _row(context, item),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, AonwHudHint item) {
    return Material(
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
              Expanded(child: _labels(context, item)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labels(BuildContext context, AonwHudHint item) {
    final text = context.aonwL10n;
    final category = switch (item.id) {
      'discovery' => (
        text.resourceText('science'),
        AonwColorTokens.scienceAccent,
      ),
      'diplomacy' => (text.activityText('diplomacy'), AonwColorTokens.info),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          style: AonwTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w800,
            color: AonwColorTokens.textPrimary,
          ),
        ),
        if (category != null) ...[
          const SizedBox(height: 5),
          _category(category.$1, category.$2),
        ],
        if (item.subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            item.subtitle,
            maxLines: item.id == 'mode' ? 2 : null,
            overflow: item.id == 'mode' ? TextOverflow.ellipsis : null,
            style: AonwTextStyles.bodySmall.copyWith(fontSize: 10),
          ),
        ],
      ],
    );
  }

  Widget _category(String label, Color accent) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.chipSurface.withAlpha(180),
      borderRadius: BorderRadius.circular(AonwRadii.chip),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(60)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      child: Text(
        label,
        style: AonwTextStyles.chipLabel.copyWith(
          color: accent,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}
