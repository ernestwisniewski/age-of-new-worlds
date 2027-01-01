part of 'empire_browser.dart';

enum _Filter {
  cities,
  idleCities,
  noFood,
  noOutput,
  exposure,
  supply,
  commitments,
  units,
  readyUnits,
  economy,
  stability,
}

final class _EmpireShortcuts extends StatelessWidget {
  const _EmpireShortcuts({
    required this.view,
    required this.stability,
    required this.commitments,
    required this.active,
    required this.onSelect,
  });

  final EmpireOverviewView view;
  final int stability;
  final int commitments;
  final _Filter? active;
  final ValueChanged<_Filter> onSelect;

  @override
  Widget build(BuildContext context) {
    final buttons = _buttons(context);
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

  List<Widget> _buttons(BuildContext context) {
    return [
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
      _shortcut(
        context,
        _Filter.stability,
        stability,
        stability < 0
            ? AonwToolbarIconData.warning
            : AonwToolbarIconData.defense,
      ),
      if (commitments > 0)
        _shortcut(
          context,
          _Filter.commitments,
          commitments,
          AonwToolbarIconData.diplomacy,
        ),
      ..._quickFilters(context),
    ];
  }

  List<Widget> _quickFilters(BuildContext context) {
    // On the overview the same destinations live in the priority list.
    if (active == null ||
        active == _Filter.commitments ||
        active == _Filter.economy ||
        active == _Filter.stability) {
      return const [];
    }
    if (active == _Filter.exposure || active == _Filter.supply) {
      return [_shortcut(context, active!, null, AonwToolbarIconData.warning)];
    }
    final idle = view.cities.where((city) => !city.producing).length;
    final noFood = view.cities.where((city) => city.noFoodDeposit).length;
    return [
      if (active == _Filter.noOutput)
        _shortcut(
          context,
          _Filter.noOutput,
          view.cities.where((city) => city.orderWithoutOutput).length,
          AonwToolbarIconData.production,
        ),
      if (idle > 0)
        _shortcut(
          context,
          _Filter.idleCities,
          idle,
          AonwToolbarIconData.production,
        ),
      if (noFood > 0)
        _shortcut(context, _Filter.noFood, noFood, AonwToolbarIconData.growth),
    ];
  }

  String _title(AonwLocalizations l10n, _Filter option) => switch (option) {
    _Filter.cities => l10n.commonCities,
    _Filter.units => l10n.unitsSection,
    _Filter.economy => l10n.selectionAction('economy'),
    _Filter.stability => l10n.resourceText('stability'),
    _Filter.commitments => l10n.empireCommitments,
    _ => _priorityTitle(l10n, option),
  };

  String _priorityTitle(AonwLocalizations l10n, _Filter option) =>
      switch (option) {
        _Filter.noFood => l10n.empireNoFoodDeposit,
        _Filter.noOutput => l10n.empireNoProductionOutput,
        _Filter.exposure => l10n.empireExposure,
        _Filter.supply => l10n.supplyDisruptions,
        _ => l10n.empireText(option.name),
      };

  String _label(AonwLocalizations l10n, _Filter option, int? count) {
    final title = _title(l10n, option);
    if (count == null) return title;
    final number = NumberFormat.decimalPattern(l10n.localeName).format(count);
    final plus = option == _Filter.stability && count > 0 ? '+' : '';
    return '$title\u00a0·\u00a0$plus$number';
  }

  Widget _shortcut(
    BuildContext context,
    _Filter option,
    int? count,
    AonwToolbarIconData icon,
  ) {
    final l10n = context.aonwL10n;
    final selected = active == option;
    return AonwDialogTab(
      buttonKey: ValueKey(('empire-filter', option.name)),
      selected: selected,
      onPressed: () => onSelect(option),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AonwSpacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AonwSpacing.sm,
          children: [
            AonwToolbarIcon(
              selected ? AonwToolbarIconData.close : icon,
              color: selected
                  ? AonwColorTokens.brandLight
                  : AonwColorTokens.brand,
              size: 16,
            ),
            Flexible(
              child: Text(
                _label(l10n, option, count),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
