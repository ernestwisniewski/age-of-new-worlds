part of 'empire_entity_rows.dart';

extension _EmpireUnitCard on EmpireUnitRow {
  Widget _unitCard(
    BuildContext context,
    VisibleUnitView unit,
    String name,
    String work,
    List<String> orders,
    List<(AonwToolbarIconData, String)> stats,
  ) {
    final l10n = context.aonwL10n;
    final type = l10n.presentationName(unit.kind.name);
    final status = _status(work, orders);
    final metrics = stats.isEmpty ? null : _metrics(stats);
    return Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Material(
        color: AonwColorTokens.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AonwRadii.panel)),
          side: BorderSide(color: AonwMapStyle.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          hint: l10n.empireShowUnitTooltip,
          child: InkWell(
            key: ValueKey(('empire-unit', unit.id)),
            onTap: () => onUnit(unit.id),
            child: Padding(
              padding: const EdgeInsets.all(AonwSpacing.md),
              child: LayoutBuilder(
                builder: (context, bounds) => _contents(
                  context,
                  bounds.maxWidth,
                  _heading(name, type),
                  status,
                  metrics,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _contents(
    BuildContext context,
    double width,
    Widget heading,
    Widget status,
    Widget? metrics,
  ) {
    final scale = MediaQuery.textScalerOf(context).scale(13);
    final wide = width >= scale * 38;
    final narrow = width < scale * 19;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        Row(
          spacing: AonwSpacing.sm,
          children: [
            ExcludeSemantics(
              child: AonwSpriteThumbnail(
                frame: MapSpriteCatalog.idleUnitSequence(summary.kind).frame(0),
                size: 48,
                fit: BoxFit.contain,
                cropToContent: true,
                raised: true,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AonwSpacing.xs,
                children: [heading, if (!narrow) status],
              ),
            ),
            if (wide && metrics != null)
              SizedBox(width: scale * 17, child: metrics),
            Tooltip(
              message: context.aonwL10n.empireShowUnitTooltip,
              excludeFromSemantics: true,
              child: const Icon(
                Icons.my_location,
                size: 20,
                color: AonwColorTokens.brand,
              ),
            ),
          ],
        ),
        if (warning case final text?)
          Text(
            text,
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.warning,
            ),
          ),
        if (narrow) status,
        if (!wide && metrics != null) metrics,
      ],
    );
  }

  Widget _heading(String name, String type) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.xs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(name, style: AonwTextStyles.cardTitle),
      if (type != name) Text(type, style: AonwTextStyles.bodySmall),
    ],
  );

  Widget _status(String work, List<String> orders) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.xs,
    children: [
      Text(
        work,
        style: AonwTextStyles.bodyStrong.copyWith(
          color: switch (summary.work) {
            UnitWorkStateView.ready => AonwColorTokens.successLight,
            UnitWorkStateView.ordered => AonwColorTokens.brandLight,
            UnitWorkStateView.waiting => AonwMapStyle.muted,
          },
        ),
      ),
      if (orders.isNotEmpty)
        Text(orders.join(' · '), style: AonwTextStyles.bodySmall),
    ],
  );

  Widget _metrics(List<(AonwToolbarIconData, String)> stats) {
    final cells = [
      for (final (icon, value) in stats)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AonwSpacing.xs,
          children: [
            AonwToolbarIcon(
              icon,
              size: 17,
              color: icon == AonwToolbarIconData.move
                  ? AonwColorTokens.info
                  : AonwColorTokens.successLight,
            ),
            Flexible(child: Text(value, style: AonwTextStyles.bodyStrong)),
          ],
        ),
    ];
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < MediaQuery.textScalerOf(context).scale(218)) {
          return Wrap(
            spacing: AonwSpacing.lg,
            runSpacing: AonwSpacing.xs,
            children: cells,
          );
        }
        return Row(children: [for (final cell in cells) Expanded(child: cell)]);
      },
    );
  }
}
