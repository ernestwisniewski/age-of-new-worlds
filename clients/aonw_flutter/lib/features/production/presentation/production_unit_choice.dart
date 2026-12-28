import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/production_view.dart';
import 'production_catalog_preferences.dart';
import 'production_choice_card.dart';
import 'production_copy.dart';

/// Keeps one production action per unit while preserving the query's exact
/// resource-option index. Resource choices never change gameplay costs here.
final class ProductionUnitChoice extends StatefulWidget {
  const ProductionUnitChoice({
    required this.unit,
    required this.cityId,
    required this.active,
    required this.enabled,
    required this.onAction,
    required this.onDetails,
    this.preferences,
    super.key,
  });

  final UnitProductionOptionView unit;
  final String cityId;
  final bool active;
  final bool enabled;
  final ValueChanged<ProductionActionView> onAction;
  final ValueChanged<ProductionTargetView> onDetails;
  final ProductionCatalogPreferences? preferences;

  @override
  State<ProductionUnitChoice> createState() => _ProductionUnitChoiceState();
}

final class _ProductionUnitChoiceState extends State<ProductionUnitChoice>
    with AutomaticKeepAliveClientMixin {
  Map<MapResource, int>? _localResources;
  VisibleUnitKind get _kind =>
      (widget.unit.option.target as UnitProductionTargetView).unit;
  Map<MapResource, int>? get _selectedResources => widget.preferences == null
      ? _localResources
      : widget.preferences!.resourceSelections[_kind];
  set _selectedResources(Map<MapResource, int>? value) {
    final preferences = widget.preferences;
    if (preferences == null) {
      _localResources = value;
    } else if (value == null) {
      preferences.resourceSelections.remove(_kind);
    } else {
      preferences.resourceSelections[_kind] = Map.unmodifiable(value);
    }
  }

  @override
  bool get wantKeepAlive => _selectedResources != null;

  @override
  void didUpdateWidget(ProductionUnitChoice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cityId != widget.cityId ||
        !sameProductionTarget(
          oldWidget.unit.option.target,
          widget.unit.option.target,
        ) ||
        !widget.unit.resourceOptions.any(
          (value) => mapEquals(value, _selectedResources),
        )) {
      _selectedResources = null;
      updateKeepAlive();
    }
  }

  int? get _selectedIndex {
    final options = widget.unit.resourceOptions;
    if (options.isEmpty) return null;
    final retained = options.indexWhere(
      (value) => mapEquals(value, _selectedResources),
    );
    if (retained >= 0) return retained;
    for (var index = 0; index < options.length; index++) {
      if (widget.unit.affordableResourceOptionIndices.contains(index)) {
        return index;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final copy = ProductionCopy.of(context);
    final unit = widget.unit;
    final index = _selectedIndex;
    final blocker =
        unit.option.blocker ??
        (index != null && !unit.affordableResourceOptionIndices.contains(index)
            ? ProductionRejectionCodeView.unitProductionMissingStrategicResource
            : null);
    return ProductionChoiceCard(
      option: unit.option,
      active: widget.active,
      blocker: blocker,
      resourceCost: _resourceCost(copy),
      resourcePicker: unit.resourceOptions.length > 1
          ? _picker(copy, index!)
          : null,
      onDetails: () => widget.onDetails(unit.option.target),
      onProduce: widget.enabled && blocker == null
          ? () => widget.onAction(
              StartUnitProductionActionView(
                cityId: widget.cityId,
                unit: (unit.option.target as UnitProductionTargetView).unit,
                resourceOptionIndex: index,
              ),
            )
          : null,
    );
  }

  String? _resourceCost(ProductionCopy copy) {
    final unit = widget.unit;
    final cost = unit.resourceOptions.length == 1
        ? _resourceLabel(copy, unit.resourceOptions.single)
        : null;
    if (unit.oilUpkeep <= 0) return cost;
    return [
      if (cost != null && cost.isNotEmpty) '${copy.oneTimeCost} · $cost',
      copy.oilUpkeep(unit.oilUpkeep),
    ].join('\n');
  }

  Widget _picker(ProductionCopy copy, int selected) => InputDecorator(
    decoration: InputDecoration(
      labelText: widget.unit.oilUpkeep > 0
          ? copy.oneTimeCost
          : copy.text(ProductionText.resources),
      enabled: widget.enabled,
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<Map<MapResource, int>>(
        key: const ValueKey('production-resource-choice'),
        value: widget.unit.resourceOptions[selected],
        style: Theme.of(context).textTheme.bodyLarge,
        isExpanded: true,
        itemHeight: null,
        items: [
          for (
            var index = 0;
            index < widget.unit.resourceOptions.length;
            index++
          )
            DropdownMenuItem(
              value: widget.unit.resourceOptions[index],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
                child: Row(
                  children: [
                    if (!widget.unit.affordableResourceOptionIndices.contains(
                      index,
                    )) ...[
                      const Icon(Icons.lock_outline, size: 16),
                      const SizedBox(width: AonwSpacing.xs),
                    ],
                    Expanded(
                      child: Text(
                        _resourceLabel(
                          copy,
                          widget.unit.resourceOptions[index],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        onChanged: !widget.enabled
            ? null
            : (resources) {
                if (!widget.enabled || resources == null) return;
                final current = widget.unit.resourceOptions
                    .where((value) => mapEquals(value, resources))
                    .firstOrNull;
                if (current == null) return;
                setState(() => _selectedResources = current);
                updateKeepAlive();
              },
      ),
    ),
  );
}

String _resourceLabel(ProductionCopy copy, Map<MapResource, int> resources) =>
    resources.entries
        .map((entry) => '${copy.resource(entry.key)} ${entry.value}')
        .join(' + ');
