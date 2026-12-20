import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import 'production_building_sort.dart';

final class ProductionBuildingSortControl extends StatelessWidget {
  const ProductionBuildingSortControl({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final ProductionBuildingSort value;
  final ValueChanged<ProductionBuildingSort> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.background.withAlpha(51),
      border: Border.all(color: AonwColorTokens.brandLight.withAlpha(68)),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ProductionBuildingSort>(
          key: const ValueKey('production-building-sort'),
          value: value,
          isExpanded: true,
          itemHeight: null,
          borderRadius: BorderRadius.circular(7),
          menuMaxHeight: MediaQuery.sizeOf(context).height * 0.65,
          dropdownColor: AonwColorTokens.surface,
          iconEnabledColor: AonwColorTokens.brand,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.brandLight,
          ),
          selectedItemBuilder: (context) => [
            for (final mode in ProductionBuildingSort.values)
              _selected(context, mode),
          ],
          items: [
            for (final mode in ProductionBuildingSort.values)
              DropdownMenuItem(
                value: mode,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
                  child: Text(
                    mode.label(context.aonwL10n),
                    key: ValueKey('sort-${mode.name}'),
                  ),
                ),
              ),
          ],
          onChanged: (mode) {
            if (mode != null) onChanged(mode);
          },
        ),
      ),
    ),
  );

  Widget _selected(BuildContext context, ProductionBuildingSort mode) =>
      Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.aonwL10n.cityProductionSortLabel,
              style: AonwTextStyles.toolbarLabel.copyWith(
                color: AonwColorTokens.textSecondary,
              ),
            ),
            Text(mode.label(context.aonwL10n)),
          ],
        ),
      );
}

final class ProductionBuildingHeader extends StatelessWidget {
  const ProductionBuildingHeader({
    required this.title,
    required this.sort,
    required this.onChanged,
    super.key,
  });
  final String title;
  final ProductionBuildingSort? sort;
  final ValueChanged<ProductionBuildingSort> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final titleWidget = Text(
          title.toUpperCase(),
          style: AonwTextStyles.labelSmall,
        );
        final value = sort;
        if (value == null) return titleWidget;
        final control = ProductionBuildingSortControl(
          value: value,
          onChanged: onChanged,
        );
        if (constraints.maxWidth >= 310 &&
            MediaQuery.textScalerOf(context).scale(14) <= 20) {
          return Row(
            children: [
              Expanded(child: titleWidget),
              SizedBox(
                width: constraints.maxWidth < 480 ? 190 : 230,
                child: control,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            titleWidget,
            const SizedBox(height: AonwSpacing.sm),
            control,
          ],
        );
      },
    ),
  );
}
