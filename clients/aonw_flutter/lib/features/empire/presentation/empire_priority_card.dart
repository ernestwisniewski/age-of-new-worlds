part of 'empire_browser.dart';

final class _PriorityGrid extends StatelessWidget {
  const _PriorityGrid({required this.items});
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final paired =
          bounds.maxWidth >= MediaQuery.textScalerOf(context).scale(610);
      return Column(
        spacing: AonwSpacing.sm,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i += paired ? 2 : 1)
            if (paired && i + 1 < items.length)
              IntrinsicHeight(
                child: Row(
                  spacing: AonwSpacing.sm,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: items[i]),
                    Expanded(child: items[i + 1]),
                  ],
                ),
              )
            else
              items[i],
        ],
      );
    },
  );
}

final class _PriorityCard extends StatelessWidget {
  const _PriorityCard({
    required this.id,
    required this.title,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.detail,
  });

  final String id;
  final String title;
  final String? detail;
  final AonwToolbarIconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final quickFilter =
        id == 'idleCities' || id == 'noFood' || id == 'readyUnits';
    return Semantics(
      key: ValueKey(('empire-priority', id)),
      button: true,
      child: Material(
        color: AonwColorTokens.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AonwRadii.panel),
          side: BorderSide(color: accent.withAlpha(75)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: quickFilter ? ValueKey(('empire-filter', id)) : null,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AonwSizes.minimumInteractive,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AonwSpacing.md,
              vertical: AonwSpacing.sm,
            ),
            child: Row(
              spacing: AonwSpacing.md,
              children: [
                _emblem(),
                Expanded(child: _labels()),
                const AonwToolbarIcon(
                  AonwToolbarIconData.arrowRight,
                  color: AonwColorTokens.brand,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emblem() => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: accent.withAlpha(25),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AonwSpacing.sm),
      child: AonwToolbarIcon(icon, color: accent, size: 18),
    ),
  );

  Widget _labels() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text(
        title,
        style: AonwTextStyles.commandLabel.copyWith(
          color: AonwColorTokens.textPrimary,
        ),
      ),
      if (detail case final text? when text.isNotEmpty)
        Text(
          text,
          style: AonwTextStyles.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
    ],
  );
}
