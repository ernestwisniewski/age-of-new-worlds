part of 'empire_browser.dart';

enum _Filter { cities, idleCities, noFood, units, readyUnits, economy }

final class _EmpireShortcuts extends StatelessWidget {
  const _EmpireShortcuts({
    required this.view,
    required this.active,
    required this.onSelect,
  });

  final EmpireOverviewView view;
  final _Filter? active;
  final ValueChanged<_Filter> onSelect;

  @override
  Widget build(BuildContext context) {
    final idle = view.cities.where((city) => !city.producing).length;
    final noFood = view.cities.where((city) => city.noFoodDeposit).length;
    final ready = view.statistics.readyUnits;
    final buttons = [
      if (view.cities.isNotEmpty)
        _shortcut(
          context,
          _Filter.cities,
          view.cities.length,
          AonwToolbarIconData.cityFilled,
        ),
      if (view.units.isNotEmpty)
        _shortcut(
          context,
          _Filter.units,
          view.units.length,
          AonwToolbarIconData.army,
        ),
      _shortcut(context, _Filter.economy, null, AonwToolbarIconData.economy),
      if (idle > 0 && active != _Filter.economy)
        _shortcut(
          context,
          _Filter.idleCities,
          idle,
          AonwToolbarIconData.production,
        ),
      if (noFood > 0 && active != _Filter.economy)
        _shortcut(context, _Filter.noFood, noFood, AonwToolbarIconData.growth),
      if (ready > 0 && active == null)
        _shortcut(context, _Filter.readyUnits, ready, AonwToolbarIconData.move),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final paired =
            buttons.length > 1 &&
            width < 550 &&
            width >= MediaQuery.textScalerOf(context).scale(300);
        return Wrap(
          spacing: AonwSpacing.sm,
          runSpacing: AonwSpacing.sm,
          children: [
            for (final (index, button) in buttons.indexed)
              SizedBox(
                width: !paired
                    ? null
                    : index.isEven && index == buttons.length - 1
                    ? width
                    : (width - AonwSpacing.sm) / 2,
                child: button,
              ),
          ],
        );
      },
    );
  }

  String _label(AonwLocalizations l10n, _Filter option, int? count) {
    final title = switch (option) {
      _Filter.cities => l10n.commonCities,
      _Filter.units => l10n.unitsSection,
      _Filter.economy => l10n.selectionAction('economy'),
      _Filter.noFood => l10n.empireNoFoodDeposit,
      _ => l10n.empireText(option.name),
    };
    final number = count == null
        ? null
        : NumberFormat.decimalPattern(l10n.localeName).format(count);
    return number == null ? title : '$title\u00a0·\u00a0$number';
  }

  Widget _shortcut(
    BuildContext context,
    _Filter option,
    int? count,
    AonwToolbarIconData icon,
  ) {
    final l10n = context.aonwL10n;
    final selected = active == option;
    return Semantics(
      selected: selected,
      child: AonwButton(
        key: ValueKey(('empire-filter', option.name)),
        variant: selected
            ? AonwButtonVariant.primary
            : AonwButtonVariant.secondary,
        icon: AonwToolbarIcon(
          selected ? AonwToolbarIconData.close : icon,
          color: selected ? AonwColorTokens.background : AonwColorTokens.brand,
          size: 16,
        ),
        label: _label(l10n, option, count),
        onPressed: () => onSelect(option),
      ),
    );
  }
}
