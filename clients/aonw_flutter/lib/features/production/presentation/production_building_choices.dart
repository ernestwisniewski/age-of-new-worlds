import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/production_ranking_view.dart';
import '../read_model/production_view.dart';
import 'production_building_sort_control.dart';
import 'production_catalog_preferences.dart';
import 'production_copy.dart';

/// Lazy building groups inside the production catalog's single viewport.
final class ProductionBuildingChoices extends StatefulWidget {
  const ProductionBuildingChoices({
    required this.cityId,
    required this.options,
    required this.choice,
    this.ranks = const [],
    this.preferences,
    this.searching = false,
    super.key,
  });

  final String cityId;
  final List<ProductionBuildingRankView> ranks;
  final List<ProductionOptionView> options;
  final Widget Function(ProductionOptionView) choice;
  final ProductionCatalogPreferences? preferences;
  final bool searching;

  @override
  State<ProductionBuildingChoices> createState() =>
      _ProductionBuildingChoicesState();
}

final class _ProductionBuildingChoicesState
    extends State<ProductionBuildingChoices> {
  late ProductionCatalogPreferences _localPreferences =
      ProductionCatalogPreferences(widget.cityId);
  ProductionCatalogPreferences get _preferences =>
      widget.preferences ?? _localPreferences;

  @override
  void didUpdateWidget(ProductionBuildingChoices oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cityId != widget.cityId) {
      _localPreferences = ProductionCatalogPreferences(widget.cityId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final (current, future, completed) = _buildingGroups(
      _preferences.buildingSort.order(
        widget.options,
        widget.ranks,
        copy.target,
      ),
    );
    return SliverMainAxisGroup(
      slivers: [
        if (widget.options.isNotEmpty)
          SliverToBoxAdapter(
            child: ProductionBuildingHeader(
              title: copy.text(ProductionText.buildings),
              sort: widget.ranks.isEmpty ? null : _preferences.buildingSort,
              onChanged: (mode) =>
                  setState(() => _preferences.buildingSort = mode),
            ),
          ),
        if (current.isNotEmpty) _choices(current),
        if (future.isNotEmpty) ...[
          _disclosure(
            'production-future-buildings',
            copy.text(ProductionText.futureBuildings),
            copy.text(ProductionText.futureBuildingsHint),
            future.length,
            _preferences.futureOpen,
            (open) => setState(() => _preferences.futureOpen = open),
          ),
          if (widget.searching || _preferences.futureOpen) _choices(future),
        ],
        if (completed.isNotEmpty) ...[
          _disclosure(
            'production-completed-buildings',
            copy.text(ProductionText.completedBuildings),
            null,
            completed.length,
            _preferences.completedOpen,
            (open) => setState(() => _preferences.completedOpen = open),
          ),
          if (widget.searching || _preferences.completedOpen)
            _choices(completed),
        ],
      ],
    );
  }

  Widget _disclosure(
    String key,
    String title,
    String? hint,
    int count,
    bool open,
    ValueChanged<bool> onChanged,
  ) => SliverToBoxAdapter(
    child: widget.searching
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
            child: Text(
              title,
              style: AonwTextStyles.commandLabel.copyWith(
                color: AonwColorTokens.brand,
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ExpansionTile(
              key: ValueKey((key, widget.cityId)),
              tilePadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: _border,
              collapsedShape: _border,
              iconColor: AonwColorTokens.brand,
              collapsedIconColor: AonwColorTokens.brand,
              backgroundColor: AonwColorTokens.background.withAlpha(120),
              collapsedBackgroundColor: AonwColorTokens.background.withAlpha(
                120,
              ),
              initiallyExpanded: open,
              title: Wrap(
                spacing: 4,
                children: [
                  Text(
                    title,
                    style: AonwTextStyles.commandLabel.copyWith(
                      color: AonwColorTokens.brand,
                    ),
                  ),
                  Text('($count)', style: AonwTextStyles.bodyStrong),
                ],
              ),
              subtitle: hint == null
                  ? null
                  : Text(
                      hint,
                      style: AonwTextStyles.bodySmall.copyWith(
                        color: AonwColorTokens.textMuted,
                      ),
                    ),
              onExpansionChanged: onChanged,
            ),
          ),
  );

  static final _border = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(7),
    side: BorderSide(color: AonwColorTokens.brand.withAlpha(110)),
  );

  Widget _choices(List<ProductionOptionView> values) => SliverList.builder(
    itemCount: values.length,
    itemBuilder: (context, index) => widget.choice(values[index]),
  );
}

(
  List<ProductionOptionView>,
  List<ProductionOptionView>,
  List<ProductionOptionView>,
)
_buildingGroups(List<ProductionOptionView> options) {
  final current = <ProductionOptionView>[];
  final future = <ProductionOptionView>[];
  final completed = <ProductionOptionView>[];
  for (final option in options) {
    if (option.availability.completedInCity) {
      completed.add(option);
    } else if (option.availability.technologyUnlocked) {
      current.add(option);
    } else {
      future.add(option);
    }
  }
  return (current, future, completed);
}
