part of 'empire_entity_rows.dart';

extension _EmpireCityCard on EmpireCityRow {
  Widget _cityCard(BuildContext context, CityView city, Widget art, Key key) {
    final l10n = context.aonwL10n;
    final action = _productionButton(l10n, city);
    final scale = MediaQuery.textScalerOf(context).scale(13);
    return Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Material(
        color: AonwColorTokens.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AonwRadii.panel)),
          side: BorderSide(color: AonwMapStyle.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide = bounds.maxWidth >= scale * 56;
            final trailingWidth = scale * 15;
            final focus = Semantics(
              button: true,
              hint: l10n.empireShowCityTooltip,
              child: InkWell(
                key: key,
                onTap: () => onCity(city.id),
                child: Padding(
                  padding: const EdgeInsets.all(AonwSpacing.md),
                  child: _details(
                    l10n,
                    city,
                    art,
                    wide,
                    trailingWidth,
                    action != null,
                  ),
                ),
              ),
            );
            if (action == null) return focus;
            if (wide) {
              return Row(
                children: [
                  Expanded(child: focus),
                  SizedBox(width: trailingWidth, child: action),
                ],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [focus, action],
            );
          },
        ),
      ),
    );
  }

  Widget? _productionButton(AonwLocalizations l10n, CityView city) {
    final choose = onProduction;
    final details = city.ownedDetails;
    if (choose == null ||
        summary.producing ||
        details == null ||
        details.productionQueue != null) {
      return null;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: AonwButton(
        key: ValueKey(('empire-production', city.id)),
        variant: AonwButtonVariant.secondary,
        label: l10n.empireChooseProduction,
        semanticLabel: '${l10n.empireChooseProduction} · ${city.name}',
        onPressed: () => choose(city.id),
      ),
    );
  }

  Widget _details(
    AonwLocalizations l10n,
    CityView city,
    Widget art,
    bool wide,
    double trailingWidth,
    bool hasAction,
  ) {
    final numbers = NumberFormat.decimalPattern(l10n.localeName);
    final metrics = _metrics(l10n, numbers);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        Row(
          spacing: AonwSpacing.sm,
          children: [
            ExcludeSemantics(child: art),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AonwSpacing.xs,
                children: [
                  Text(city.name, style: AonwTextStyles.cardTitle),
                  if (!wide || hasAction) _order(l10n, city, numbers),
                  ..._warnings(l10n),
                ],
              ),
            ),
            Tooltip(
              message: l10n.empireShowCityTooltip,
              excludeFromSemantics: true,
              child: const Icon(
                Icons.my_location,
                size: 20,
                color: AonwColorTokens.brand,
              ),
            ),
            if (wide) ...[
              SizedBox(width: trailingWidth * 1.5, child: metrics),
              // Keep the output columns aligned with cities awaiting orders.
              if (!hasAction)
                SizedBox(
                  width: trailingWidth - AonwSpacing.sm,
                  child: _order(l10n, city, numbers),
                ),
            ],
          ],
        ),
        if (!wide) metrics,
      ],
    );
  }

  List<Widget> _warnings(AonwLocalizations l10n) => [
    for (final reason in [
      if (summary.orderWithoutOutput) l10n.empireNoProductionOutput,
      if (summary.noFoodDeposit) l10n.empireNoFoodDeposit,
    ])
      Text(
        reason,
        style: AonwTextStyles.bodyStrong.copyWith(
          color: AonwColorTokens.warning,
        ),
      ),
  ];

  Widget _order(AonwLocalizations l10n, CityView city, NumberFormat numbers) {
    final queue = city.ownedDetails?.productionQueue;
    if (!summary.producing) {
      return Text(
        l10n.empireText('idle'),
        style: AonwTextStyles.bodyStrong.copyWith(
          color: AonwColorTokens.warning,
        ),
      );
    }
    if (queue == null) {
      return Text(l10n.empireText('producing'), style: AonwTextStyles.body);
    }
    final name = queue.localizedName(l10n);
    final invested =
        queue.investedProduction > 0 && queue.targetKind != 'project'
        ? ' · ${l10n.productionText('invested')} ${numbers.format(queue.investedProduction)}'
        : '';
    return Text(
      '$name$invested',
      semanticsLabel: '${l10n.productionText('current')} · $name$invested',
      style: AonwTextStyles.bodySmall.copyWith(color: AonwMapStyle.muted),
    );
  }

  Widget _metrics(AonwLocalizations l10n, NumberFormat numbers) {
    final cells = [
      for (final (label, amount, icon, color) in [
        (
          l10n.empireText('population'),
          summary.population,
          AonwToolbarIconData.population,
          AonwMapStyle.muted,
        ),
        (
          l10n.empireStatsCitiesProducing,
          summary.production,
          AonwToolbarIconData.production,
          AonwColorTokens.brandLight,
        ),
        (
          l10n.cityEconomyText('foodDeposit'),
          summary.food,
          AonwToolbarIconData.growth,
          summary.food > 0
              ? AonwColorTokens.successLight
              : AonwColorTokens.warning,
        ),
        (
          l10n.empireText('science'),
          summary.science,
          AonwToolbarIconData.science,
          AonwColorTokens.scienceAccent,
        ),
        (
          l10n.empireStatsMetricGold,
          summary.gold,
          AonwToolbarIconData.commerce,
          AonwMapStyle.gold,
        ),
      ])
        _metric(label, numbers.format(amount), icon, color),
    ];
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < MediaQuery.textScalerOf(context).scale(240)) {
          return Wrap(
            spacing: AonwSpacing.sm,
            runSpacing: AonwSpacing.xs,
            children: cells,
          );
        }
        return Row(
          children: [
            for (final cell in cells) Expanded(child: Center(child: cell)),
          ],
        );
      },
    );
  }

  Widget _metric(
    String label,
    String value,
    AonwToolbarIconData icon,
    Color color,
  ) => Tooltip(
    message: '$label · $value',
    excludeFromSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AonwSpacing.xs,
      children: [
        AonwToolbarIcon(icon, color: color, size: 17),
        Flexible(
          child: Text(
            value,
            semanticsLabel: '$label $value',
            style: AonwTextStyles.commandLabel.copyWith(
              color: AonwColorTokens.textBright,
            ),
          ),
        ),
      ],
    ),
  );
}
