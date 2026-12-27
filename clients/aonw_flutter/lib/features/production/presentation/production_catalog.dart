import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/production_view.dart';
import 'production_building_choices.dart';
import 'production_catalog_filter.dart';
import 'production_catalog_preferences.dart';
import 'production_catalog_search.dart';
import 'production_choice_card.dart';
import 'production_copy.dart';
import 'production_unit_choice.dart';

final class ProductionCatalog extends StatefulWidget {
  const ProductionCatalog({
    required this.options,
    required this.enabled,
    required this.onAction,
    required this.onDetails,
    required this.preferences,
    this.onShowFullCatalog,
    this.header,
    super.key,
  });

  final ProductionOptionsView options;
  final bool enabled;
  final ValueChanged<ProductionActionView> onAction;
  final ValueChanged<ProductionTargetView> onDetails;
  final Widget? header;
  final VoidCallback? onShowFullCatalog;
  final ProductionCatalogPreferences preferences;

  @override
  State<ProductionCatalog> createState() => _ProductionCatalogState();
}

final class _ProductionCatalogState extends State<ProductionCatalog> {
  late final _search = TextEditingController(text: widget.preferences.query);
  late final _scroll = ScrollController(
    initialScrollOffset: widget.preferences.scrollOffset,
    keepScrollOffset: false,
  )..addListener(_rememberScroll);

  @override
  void initState() {
    super.initState();
    widget.preferences.reconcile(widget.options);
  }

  @override
  void didUpdateWidget(ProductionCatalog oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.preferences.reconcile(widget.options);
    if (!identical(oldWidget.preferences, widget.preferences)) {
      _search.text = widget.preferences.query;
      if (_scroll.hasClients) _scroll.jumpTo(widget.preferences.scrollOffset);
    }
  }

  void _rememberScroll() => widget.preferences.scrollOffset = _scroll.offset;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _searchChanged(String value) {
    setState(() => widget.preferences.query = value);
    widget.preferences.scrollOffset = 0;
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    return LayoutBuilder(
      builder: (context, bounds) {
        final compact = bounds.maxWidth < 480;
        final inset = EdgeInsets.symmetric(horizontal: compact ? 10 : 14);
        final scrollSearch =
            bounds.maxHeight < MediaQuery.textScalerOf(context).scale(112);
        final search = widget.onShowFullCatalog == null
            ? ProductionCatalogSearch(
                controller: _search,
                onChanged: _searchChanged,
              )
            : null;
        return Column(
          children: [
            if (search != null && !scrollSearch)
              Padding(padding: inset, child: search),
            Expanded(
              child: CustomScrollView(
                key: const ValueKey('production-catalog-scroll'),
                controller: _scroll,
                slivers: [
                  if (widget.header != null)
                    SliverToBoxAdapter(child: widget.header),
                  SliverPadding(
                    padding: inset,
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        if (search != null && scrollSearch)
                          SliverToBoxAdapter(child: search),
                        ..._slivers(copy),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _slivers(ProductionCopy copy) {
    final options = widget.options;
    if (widget.onShowFullCatalog != null) {
      return [_buildings(options.buildings)];
    }
    final query = widget.preferences.query;
    final results = ProductionCatalogFilter(options, copy, query);
    return [
      if (results.isEmpty) _emptySearch(copy),
      _buildings(results.buildings),
      _units(copy, results),
      _section(copy.text(ProductionText.wonders), [
        for (final option in results.wonders)
          (_) => _choice(
            option,
            StartWonderActionView(
              cityId: options.cityId,
              wonder: (option.target as WonderProductionTargetView).wonder,
            ),
          ),
      ]),
      _section(copy.text(ProductionText.specializations), [
        for (final option in results.specializations)
          (_) => _specialization(copy, option),
      ]),
      _section(copy.text(ProductionText.projects), [
        for (final option in results.projects)
          (_) => _choice(
            option,
            StartCityProjectActionView(
              cityId: options.cityId,
              project: (option.target as ProjectProductionTargetView).project,
            ),
          ),
      ]),
      const SliverToBoxAdapter(child: SizedBox(height: AonwSpacing.md)),
    ];
  }

  Widget _emptySearch(ProductionCopy copy) => SliverToBoxAdapter(
    child: Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AonwSpacing.md),
        child: Text(
          copy.text(
            widget.preferences.query.trim().isEmpty
                ? ProductionText.empty
                : ProductionText.noSearchResults,
          ),
          key: const ValueKey('production-no-search-results'),
        ),
      ),
    ),
  );

  Widget _buildings(List<ProductionOptionView> options) =>
      ProductionBuildingChoices(
        cityId: widget.options.cityId,
        currentTarget: widget.options.currentTarget,
        onShowFullCatalog: widget.onShowFullCatalog,
        preferences: widget.preferences,
        searching: widget.preferences.query.trim().isNotEmpty,
        options: options,
        ranks: widget.options.buildingRanks,
        choice: (option) => _choice(
          option,
          StartBuildingActionView(
            cityId: widget.options.cityId,
            building: (option.target as BuildingProductionTargetView).building,
          ),
        ),
      );

  Widget _units(ProductionCopy copy, ProductionCatalogFilter results) =>
      _section(copy.text(ProductionText.units), [
        for (final unit in results.units)
          (_) => ProductionUnitChoice(
            key: ValueKey((
              'production-unit',
              widget.options.cityId,
              _targetKey(unit.option.target),
            )),
            unit: unit,
            preferences: widget.preferences,
            cityId: widget.options.cityId,
            active: widget.options.isCurrent(unit.option.target),
            enabled: widget.enabled,
            onAction: widget.onAction,
            onDetails: widget.onDetails,
          ),
      ]);

  Widget _choice(ProductionOptionView option, ProductionActionView action) =>
      ProductionChoiceCard(
        key: ValueKey((
          'production-choice',
          action.runtimeType,
          _targetKey(option.target),
        )),
        option: option,
        onDetails: option.target is ProjectProductionTargetView
            ? null
            : () => widget.onDetails(option.target),
        active: widget.options.isCurrent(option.target),
        onProduce: widget.enabled && option.blocker == null
            ? () => widget.onAction(action)
            : null,
      );

  Widget _specialization(
    ProductionCopy copy,
    CitySpecializationOptionView option,
  ) {
    final reason = copy.rejection(option.blocker);
    return Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: OutlinedButton(
        onPressed: widget.enabled && option.blocker == null
            ? () => widget.onAction(
                SetCitySpecializationActionView(
                  cityId: widget.options.cityId,
                  specialization: option.specialization,
                ),
              )
            : null,
        child: Text(
          '${copy.cityContent(option.specialization)} · '
          '${copy.text(ProductionText.requires)} ${copy.cityContent(option.requiredBuilding)}'
          '${reason == null ? '' : ' · $reason'}',
        ),
      ),
    );
  }
}

Widget _section(String title, List<WidgetBuilder> rows) => SliverMainAxisGroup(
  slivers: [
    if (rows.isNotEmpty) ...[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(
            top: AonwSpacing.md,
            bottom: AonwSpacing.sm,
          ),
          child: Text(
            title.toUpperCase(),
            style: AonwTextStyles.commandLabel.copyWith(
              color: AonwColorTokens.brand,
            ),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: rows.length,
        itemBuilder: (context, index) => rows[index](context),
      ),
    ],
  ],
);

String _targetKey(ProductionTargetView target) => switch (target) {
  BuildingProductionTargetView(:final building) => building,
  UnitProductionTargetView(:final unit) => unit.name,
  WonderProductionTargetView(:final wonder) => wonder,
  ProjectProductionTargetView(:final project) => project,
};
