import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';

final class EmpireGoldSources extends StatelessWidget {
  const EmpireGoldSources({
    required this.player,
    required this.onCity,
    super.key,
  });

  final PlayerMapView player;
  final ValueChanged<String> onCity;

  @override
  Widget build(BuildContext context) {
    final forecast = player.economy.forecast;
    final cities = _income(forecast.citySources);
    final projects = _income(forecast.projectSources);
    final upkeep = forecast.upkeep.sources.where(
      (item) => item.paidUnitCount > 0 && item.amount > 0,
    );
    if (cities.isEmpty && projects.isEmpty && upkeep.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = context.aonwL10n;
    return Material(
      key: PageStorageKey(('empire-gold', player.actorPlayerId)),
      color: AonwColorTokens.card,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AonwRadii.panel)),
        side: BorderSide(color: AonwMapStyle.line),
      ),
      child: ExpansionTile(
        key: const ValueKey('empire-gold-sources'),
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: AonwSpacing.md),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        iconColor: AonwColorTokens.brand,
        collapsedIconColor: AonwColorTokens.brand,
        leading: const AonwToolbarIcon(
          AonwToolbarIconData.commerce,
          size: 20,
          color: AonwColorTokens.brand,
        ),
        title: Text(
          l10n.empireGoldSources,
          style: AonwTextStyles.commandLabel.copyWith(
            color: AonwColorTokens.brandLight,
          ),
        ),
        children: [
          Builder(
            builder: (context) => _breakdown(context, cities, projects, upkeep),
          ),
        ],
      ),
    );
  }

  List<_Income> _income(List<PlayerGoldIncomeSourceView> sources) => [
    for (final item in sources)
      if (item.amount > 0)
        if (player.controlledCityById(item.cityId)?.name.trim() case final name?
            when name.isNotEmpty)
          (id: item.cityId, name: name, amount: item.amount),
  ];

  Widget _breakdown(
    BuildContext context,
    List<_Income> cities,
    List<_Income> projects,
    Iterable<PlayerUnitUpkeepSourceView> upkeep,
  ) {
    final l10n = context.aonwL10n;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cities.isNotEmpty) ...[
          _heading(l10n.resourceText('cityIncome')),
          for (final city in cities) _incomeRow(l10n, city, number),
        ],
        if (projects.isNotEmpty) ...[
          _heading(l10n.resourceText('projectIncome')),
          for (final city in projects)
            _incomeRow(l10n, city, number, project: true),
        ],
        if (upkeep.isNotEmpty) ...[
          _heading(l10n.resourceText('upkeep')),
          for (final item in upkeep)
            _GoldRow(
              key: ValueKey(('empire-gold-upkeep', item.kind.name)),
              label:
                  '${l10n.presentationName(item.kind.name)} ×${number.format(item.paidUnitCount)}',
              value: number.format(-item.amount),
            ),
        ],
      ],
    );
  }

  Widget _heading(String label) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(
        label,
        style: AonwTextStyles.bodyStrong.copyWith(color: AonwColorTokens.brand),
      ),
    ),
  );

  Widget _incomeRow(
    AonwLocalizations l10n,
    _Income city,
    NumberFormat number, {
    bool project = false,
  }) {
    final key = project ? 'empire-gold-project' : 'empire-gold-city';
    return Semantics(
      button: true,
      hint: l10n.empireShowCityTooltip,
      child: InkWell(
        key: ValueKey((key, city.id)),
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        onTap: () => onCity(city.id),
        child: _GoldRow(
          label: project
              ? '${city.name} · ${l10n.resourceText('wealth')}'
              : city.name,
          value: '+${number.format(city.amount)}',
          income: true,
        ),
      ),
    );
  }
}

typedef _Income = ({String id, String name, int amount});

final class _GoldRow extends StatelessWidget {
  const _GoldRow({
    required this.label,
    required this.value,
    this.income = false,
    super.key,
  });
  final String label;
  final String value;
  final bool income;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      constraints: BoxConstraints(
        minHeight: income ? AonwSizes.minimumInteractive : 32,
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AonwMapStyle.line)),
      ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final title = Text(label, style: AonwTextStyles.body);
          final amount = Text(
            value,
            textAlign: TextAlign.end,
            style: AonwTextStyles.bodyStrong.copyWith(
              color: income
                  ? AonwColorTokens.successLight
                  : AonwMapStyle.dangerText,
            ),
          );
          final stacked =
              bounds.maxWidth < MediaQuery.textScalerOf(context).scale(12) * 17;
          return Row(
            spacing: AonwSpacing.sm,
            children: [
              if (income)
                const Icon(
                  Icons.my_location,
                  size: 16,
                  color: AonwColorTokens.brand,
                ),
              if (stacked)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [title, amount],
                  ),
                )
              else ...[
                Expanded(child: title),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: bounds.maxWidth * 0.45),
                  child: amount,
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}
