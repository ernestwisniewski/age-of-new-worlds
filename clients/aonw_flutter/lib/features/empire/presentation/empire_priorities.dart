part of 'empire_browser.dart';

/// Review the current recipient's projection, without querying or consuming
/// the turn queue. Several items can point to the same city for different reasons.
final class _Priorities extends StatelessWidget {
  const _Priorities({
    required this.view,
    required this.withdrawals,
    required this.supply,
    required this.player,
    required this.onResearch,
    required this.expanded,
    required this.onExpand,
    required this.onSelect,
  });

  final EmpireOverviewView view;
  final List<EmpireWithdrawal> withdrawals;
  final List<_SupplyIssue> supply;
  final PlayerMapView player;
  final VoidCallback? onResearch;
  final bool expanded;
  final VoidCallback onExpand;
  final ValueChanged<_Filter> onSelect;

  static const _limit = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final items = _items(l10n, number);
    final remaining = items.length - _limit;
    return Column(
      key: const ValueKey('empire-priorities'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        _heading(l10n, number),
        if (items.isEmpty)
          Row(
            spacing: AonwSpacing.sm,
            children: [
              const AonwToolbarIcon(
                AonwToolbarIconData.checkCircle,
                color: AonwColorTokens.success,
                size: 18,
              ),
              Expanded(
                child: Text(
                  l10n.empireNoPriorities,
                  style: AonwTextStyles.body,
                ),
              ),
            ],
          )
        else
          _PriorityGrid(items: items.take(_limit).toList()),
        if (remaining > 0)
          Semantics(
            expanded: expanded,
            child: TextButton.icon(
              key: const ValueKey('empire-toggle-priorities'),
              onPressed: onExpand,
              icon: AonwToolbarIcon(
                expanded
                    ? AonwToolbarIconData.chevronUp
                    : AonwToolbarIconData.chevronDown,
                size: 16,
                color: AonwColorTokens.brand,
              ),
              label: Text(
                expanded
                    ? l10n.empireFewerPriorities
                    : '${l10n.empireMorePriorities} · ${number.format(remaining)}',
              ),
            ),
          ),
        // Keep the toggle in place so the next Tab or gamepad step reaches
        // the first revealed priority without scrolling the button away.
        if (expanded && remaining > 0)
          _PriorityGrid(items: items.skip(_limit).toList()),
      ],
    );
  }

  Widget _heading(AonwLocalizations l10n, NumberFormat number) => Semantics(
    header: true,
    child: LayoutBuilder(
      builder: (context, bounds) {
        final space = bounds.maxWidth - 16 - 3 * AonwSpacing.sm;
        return Row(
          spacing: AonwSpacing.sm,
          children: [
            const AonwToolbarIcon(
              AonwToolbarIconData.flag,
              size: 16,
              color: AonwColorTokens.brand,
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: space * .62),
              child: Text(
                l10n.empirePriorities.toUpperCase(),
                style: AonwTextStyles.sectionHeader.copyWith(
                  color: AonwColorTokens.brandLight,
                  fontSize: 11,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AonwMapStyle.line)),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: space * .38),
              child: Text(
                '${l10n.resourceText('turn')} ${number.format(player.turn)}',
                textAlign: TextAlign.end,
                style: AonwTextStyles.bodySmall,
              ),
            ),
          ],
        );
      },
    ),
  );

  List<Widget> _items(AonwLocalizations l10n, NumberFormat number) {
    final shortages = player.economy.strategicResourceShortages;
    final idle = view.cities.where((city) => !city.producing).toList();
    final stalled = view.cities
        .where((city) => city.orderWithoutOutput)
        .toList();
    final noFood = view.cities.where((city) => city.noFoodDeposit).toList();

    return [
      ..._urgent(l10n, number),
      if (supply.isNotEmpty) _supplyPriority(l10n, number),
      if (idle.isNotEmpty)
        _cities(
          _Filter.idleCities,
          l10n.empireText('idleCities'),
          idle,
          number,
        ),
      if (stalled.isNotEmpty)
        _cities(
          _Filter.noOutput,
          l10n.empireNoProductionOutput,
          stalled,
          number,
        ),
      if (shortages.isNotEmpty)
        _PriorityCard(
          id: 'shortages',
          icon: AonwToolbarIconData.resources,
          accent: AonwColorTokens.resourcesAccent,
          title: l10n.empireResourceShortage,
          detail: shortages
              .map((r) => l10n.presentationName(r.name))
              .join(', '),
          onTap: () => onSelect(_Filter.economy),
        ),
      if (view.statistics.readyUnits > 0) _readyUnits(l10n, number),
      if (noFood.isNotEmpty)
        _cities(_Filter.noFood, l10n.empireNoFoodDeposit, noFood, number),
    ];
  }

  List<Widget> _urgent(AonwLocalizations l10n, NumberFormat number) {
    final exposure = EmpireExposure.forPlayer(player, view);
    final forecast = player.economy.forecast;
    final warning = forecast.treasuryWarning;
    final stability = forecast.stability;
    // Put immediate risks and required decisions before routine inspections.
    return [
      if (exposure.cityIds.isNotEmpty || exposure.unitIds.isNotEmpty)
        _defense(l10n, number, exposure),
      if (withdrawals.isNotEmpty) _withdrawal(l10n, number),
      if (onResearch case final open?)
        _PriorityCard(
          id: 'research',
          icon: AonwToolbarIconData.science,
          accent: AonwColorTokens.scienceAccent,
          title: l10n.researchText('selectionRequired'),
          onTap: open,
        ),
      if (warning != TreasuryWarningView.none)
        _PriorityCard(
          id: 'treasury',
          icon: AonwToolbarIconData.economy,
          accent: warning == TreasuryWarningView.negativeBalance
              ? AonwMapStyle.dangerText
              : AonwColorTokens.warning,
          title: warning == TreasuryWarningView.negativeBalance
              ? l10n.empireTreasuryNegative
              : l10n.empireTreasuryRisk,
          detail:
              '${l10n.resourceText('treasury')} ${number.format(forecast.treasury)} · ${l10n.resourceText('netPerTurn')} ${empireSigned(number, forecast.netPerTurn)}',
          onTap: () => onSelect(_Filter.economy),
        ),
      if (stability.band == PlayerStabilityBandView.unrest ||
          stability.band == PlayerStabilityBandView.strained)
        _PriorityCard(
          id: 'stability',
          icon: AonwToolbarIconData.defense,
          accent: AonwColorTokens.warning,
          title: l10n.empireStabilityForecast,
          detail:
              '${l10n.resourceText(stability.band.name)} · ${empireSigned(number, stability.effectiveNet)}',
          onTap: () => onSelect(_Filter.stability),
        ),
    ];
  }

  Widget _withdrawal(AonwLocalizations l10n, NumberFormat number) {
    final due = withdrawals.first.due;
    return _PriorityCard(
      id: 'withdrawal',
      icon: AonwToolbarIconData.warning,
      accent: due <= player.turn + 1
          ? AonwMapStyle.dangerText
          : AonwColorTokens.warning,
      title: l10n.empireWithdrawalRisk,
      detail:
          '${l10n.unitsSection} · ${number.format(withdrawals.length)}   '
          '${empirePromiseDeadline(l10n, player.turn, due)}',
      onTap: () => onSelect(_Filter.commitments),
    );
  }

  Widget _defense(
    AonwLocalizations l10n,
    NumberFormat number,
    EmpireExposure exposure,
  ) => _PriorityCard(
    id: 'exposure',
    icon: AonwToolbarIconData.crossedSwords,
    accent: AonwMapStyle.dangerText,
    title: l10n.empireExposure,
    detail: [
      if (exposure.cityIds.isNotEmpty)
        '${l10n.commonCities} · ${number.format(exposure.cityIds.length)}',
      if (exposure.unitIds.isNotEmpty)
        '${l10n.unitsSection} · ${number.format(exposure.unitIds.length)}',
    ].join('   '),
    onTap: () => onSelect(_Filter.exposure),
  );

  Widget _readyUnits(
    AonwLocalizations l10n,
    NumberFormat number,
  ) => _PriorityCard(
    id: 'readyUnits',
    icon: AonwToolbarIconData.move,
    accent: AonwColorTokens.successLight,
    title:
        '${l10n.empireText('readyUnits')} · ${number.format(view.statistics.readyUnits)}',
    detail: _unitNames(l10n),
    onTap: () => onSelect(_Filter.readyUnits),
  );

  String _unitNames(AonwLocalizations l10n) {
    final names = <String>{};
    for (final row in view.units) {
      if (row.work != UnitWorkStateView.ready) continue;
      final unit = player.controlledUnitById(row.unitId);
      if (unit == null) continue;
      names.add(EmpireUnitRow.displayName(l10n, unit));
      if (names.length > 2) break;
    }
    return _preview(names.take(2).toList(), names.length);
  }

  Widget _cities(
    _Filter filter,
    String title,
    List<EmpireCitySummaryView> cities,
    NumberFormat number,
  ) => _PriorityCard(
    id: filter.name,
    icon: filter == _Filter.noFood
        ? AonwToolbarIconData.growth
        : AonwToolbarIconData.production,
    accent: filter == _Filter.noFood
        ? AonwColorTokens.info
        : AonwColorTokens.resourcesAccent,
    title: '$title · ${number.format(cities.length)}',
    detail: _preview([
      for (final row in cities.take(2))
        if (player.controlledCityById(row.cityId) case final city?) city.name,
    ], cities.length),
    onTap: () => onSelect(filter),
  );

  String _preview(List<String> labels, int count) =>
      '${labels.join(', ')}${count > labels.length ? '…' : ''}';
}

extension _EmpireDefense on _EmpireBrowserState {
  List<Widget> _exposedTargets(BuildContext context) {
    final l10n = context.aonwL10n;
    final exposure = EmpireExposure.forPlayer(widget.player, widget.view);
    return [
      Text(l10n.empireExposureHint, style: AonwTextStyles.body),
      const SizedBox(height: AonwSpacing.md),
      if (exposure.cityIds.isNotEmpty) ...[
        Text(l10n.commonCities, style: AonwTextStyles.cardTitle),
        const SizedBox(height: AonwSpacing.sm),
        for (final row in widget.view.cities)
          if (exposure.cityIds.contains(row.cityId))
            EmpireCityRow(
              summary: row,
              player: widget.player,
              onCity: widget.onCity,
              shortcut: true,
            ),
      ],
      if (exposure.unitIds.isNotEmpty) ...[
        Text(l10n.unitsSection, style: AonwTextStyles.cardTitle),
        const SizedBox(height: AonwSpacing.sm),
        for (final row in widget.view.units)
          if (exposure.unitIds.contains(row.unitId))
            EmpireUnitRow(
              summary: row,
              player: widget.player,
              onUnit: widget.onUnit,
              showSprite: true,
              movementUnitsPerPoint: widget.view.movementUnitsPerPoint,
            ),
      ],
    ];
  }
}
