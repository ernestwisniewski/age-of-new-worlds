import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../read_model/production_ranking_view.dart';
import '../read_model/production_view.dart';
import 'production_building_sort.dart';
import 'production_building_sort_control.dart';
import 'production_catalog_preferences.dart';
import 'production_copy.dart';

/// Lazy building groups inside the production catalog's single viewport.
final class ProductionBuildingChoices extends StatefulWidget {
  const ProductionBuildingChoices({
    required this.cityId,
    required this.options,
    required this.choice,
    this.currentTarget,
    this.ranks = const [],
    this.preferences,
    this.onShowFullCatalog,
    this.searching = false,
    super.key,
  });

  final String cityId;
  final ProductionTargetView? currentTarget;
  final List<ProductionBuildingRankView> ranks;
  final List<ProductionOptionView> options;
  final Widget Function(ProductionOptionView) choice;
  final ProductionCatalogPreferences? preferences;
  final VoidCallback? onShowFullCatalog;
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
    final buildable = current.where(_canStart).toList();
    if (widget.onShowFullCatalog case final showAll?) {
      return _stabilityChoices(context.aonwL10n, buildable, showAll);
    }
    if (widget.options.isEmpty) return const SliverToBoxAdapter();
    final visible = _visibleChoices(current, buildable);
    return SliverMainAxisGroup(
      slivers: [
        _header(copy.text(ProductionText.buildings), _filter(buildable.length)),
        if (visible.isNotEmpty) _choices(visible),
        if (_preferences.buildableOnly && visible.isEmpty) _showAll(context),
        if (!_preferences.buildableOnly) ...[
          ..._group(
            'production-future-buildings',
            copy.text(ProductionText.futureBuildings),
            copy.text(ProductionText.futureBuildingsHint),
            future,
            _preferences.futureOpen,
            (open) => setState(() => _preferences.futureOpen = open),
          ),
          ..._group(
            'production-completed-buildings',
            copy.text(ProductionText.completedBuildings),
            null,
            completed,
            _preferences.completedOpen,
            (open) => setState(() => _preferences.completedOpen = open),
          ),
        ],
      ],
    );
  }

  Widget _header(
    String title,
    Widget? filter, {
    Key? key,
    bool sortable = true,
  }) => SliverToBoxAdapter(
    child: ProductionBuildingHeader(
      key: key,
      title: title,
      filter: filter,
      sort: sortable && widget.ranks.isNotEmpty
          ? _preferences.buildingSort
          : null,
      onChanged: (mode) => setState(() => _preferences.buildingSort = mode),
    ),
  );

  Widget _stabilityChoices(
    AonwLocalizations l10n,
    List<ProductionOptionView> buildable,
    VoidCallback showAll,
  ) {
    // The ruleset identifies order sources. Eligibility and prices always
    // come from the same current options as the rest of the catalog.
    const sources = {
      'townHall',
      'courthouse',
      'governorsOffice',
      'ministries',
      'monument',
    };
    final choices = [
      for (final option in buildable)
        if (option.target case BuildingProductionTargetView(
          :final building,
        ) when sources.contains(building))
          option,
    ];
    return SliverMainAxisGroup(
      slivers: [
        _header(
          l10n.productionStabilityBuildings,
          OutlinedButton(
            key: const ValueKey('production-show-full-catalog'),
            onPressed: showAll,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AonwSizes.minimumInteractive),
              textStyle: AonwTextStyles.commandLabel,
            ),
            child: Text(
              l10n.productionShowFullCatalog,
              textAlign: TextAlign.center,
            ),
          ),
          key: const ValueKey('production-stability-buildings'),
          sortable: choices.length > 1,
        ),
        if (choices.isEmpty)
          SliverToBoxAdapter(
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.productionStabilityEmpty,
                key: const ValueKey('production-stability-empty'),
                style: AonwTextStyles.body,
              ),
            ),
          )
        else
          _choices(choices),
      ],
    );
  }

  List<ProductionOptionView> _visibleChoices(
    List<ProductionOptionView> current,
    List<ProductionOptionView> buildable,
  ) {
    if (_preferences.buildableOnly) return buildable;
    if (_preferences.buildingSort != ProductionBuildingSort.recommended) {
      return current;
    }
    // Keep the engine ranking within each group. A locked building should
    // never head the recommendations when a valid choice exists.
    return [...buildable, ...current.where((option) => !_canStart(option))];
  }

  // The active building can still be inspected but cannot be started again.
  bool _canStart(ProductionOptionView option) {
    final active = widget.currentTarget;
    return option.blocker == null &&
        (active == null || !sameProductionTarget(active, option.target));
  }

  void _toggleBuildable() =>
      setState(() => _preferences.buildableOnly = !_preferences.buildableOnly);

  Widget? _filter(int count) {
    final selected = _preferences.buildableOnly;
    if (!selected && (count == 0 || count == widget.options.length)) {
      return null;
    }
    return OutlinedButton.icon(
      key: const ValueKey('production-buildable-only'),
      onPressed: _toggleBuildable,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, AonwSizes.minimumInteractive),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        backgroundColor: selected
            ? AonwColorTokens.brand.withAlpha(38)
            : Colors.transparent,
        foregroundColor: selected
            ? AonwColorTokens.brandLight
            : AonwColorTokens.textPrimary,
        side: BorderSide(
          color: selected
              ? AonwColorTokens.brand
              : AonwColorTokens.brandLight.withAlpha(68),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: AonwTextStyles.commandLabel,
      ),
      icon: Icon(
        selected ? Icons.check_rounded : Icons.filter_alt_outlined,
        size: 18,
      ),
      label: Semantics(
        toggled: selected,
        child: Text(context.aonwL10n.productionBuildableNow(count)),
      ),
    );
  }

  Widget _showAll(BuildContext context) => SliverToBoxAdapter(
    child: TextButton(
      key: const ValueKey('production-show-all-buildings'),
      onPressed: _toggleBuildable,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, AonwSizes.minimumInteractive),
      ),
      child: Text(context.aonwL10n.productionShowAllBuildings),
    ),
  );

  List<Widget> _group(
    String key,
    String title,
    String? hint,
    List<ProductionOptionView> options,
    bool open,
    ValueChanged<bool> onChanged,
  ) => [
    if (options.isNotEmpty) ...[
      _disclosure(key, title, hint, options.length, open, onChanged),
      if (widget.searching || open) _choices(options),
    ],
  ];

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
