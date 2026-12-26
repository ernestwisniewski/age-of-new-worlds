import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/production_inspection_state.dart';
import '../application/production_state.dart';
import '../read_model/production_details_view.dart';
import '../read_model/production_view.dart';
import 'production_building_comparison.dart';
import 'production_catalog_filter.dart';
import 'production_catalog_search.dart';
import 'production_copy.dart';

/// Both forecasts must come from an inspection of this catalog's city and turn.
ProductionDetailsView? comparableBuilding(ProductionState state) {
  final options = state.options;
  if (!state.catalogOpen ||
      state.loading ||
      state.commandPending ||
      options == null ||
      options.cityId != state.cityId) {
    return null;
  }
  if (state.inspection
      case ProductionInspectionState(
        loading: false,
        failure: null,
        :final target,
        details: final details?,
      )
      when sameProductionTarget(target, details.option.target) &&
          _matchesBuilding(details, options)) {
    return details;
  }
  return null;
}

bool _matchesBuilding(
  ProductionDetailsView details,
  ProductionOptionsView options,
) =>
    details.option.target is BuildingProductionTargetView &&
    details.effects is BuildingProductionDetailsView &&
    details.cityId == options.cityId &&
    details.stamp.matches(options.stamp) &&
    !details.option.availability.completedInCity &&
    options.optionFor(details.option.target)?.availability.completedInCity ==
        false;

final class ProductionComparisonControls extends StatelessWidget {
  const ProductionComparisonControls({
    required this.options,
    required this.current,
    required this.reference,
    required this.onSelect,
    required this.onClear,
    super.key,
  });

  final ProductionOptionsView options;
  final ProductionDetailsView current;
  final ProductionDetailsView? reference;
  final ValueChanged<ProductionTargetView> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final pinned = reference;
    final original = pinned ?? current;
    final alternatives = options.buildings
        .where(
          (option) =>
              !option.availability.completedInCity &&
              !sameProductionTarget(option.target, original.option.target) &&
              !sameProductionTarget(option.target, current.option.target),
        )
        .toList();
    final comparing =
        pinned != null &&
        !sameProductionTarget(pinned.option.target, current.option.target);
    if (!comparing && alternatives.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (comparing) ...[
            ProductionBuildingComparison(reference: pinned, candidate: current),
            TextButton.icon(
              key: const ValueKey('end-building-comparison'),
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded, size: 18),
              label: Text(context.aonwL10n.productionClearComparison),
            ),
          ],
          if (alternatives.isNotEmpty)
            _Picker(
              key: ValueKey(current.option.target),
              options: alternatives,
              onSelect: onSelect,
            ),
        ],
      ),
    );
  }
}

/// Use the details scroll view, including on short screens and at large text
/// scales. Its search is independent of the catalog kept behind the dialog.
final class _Picker extends StatefulWidget {
  const _Picker({required this.options, required this.onSelect, super.key});

  final List<ProductionOptionView> options;
  final ValueChanged<ProductionTargetView> onSelect;

  @override
  State<_Picker> createState() => _PickerState();
}

final class _PickerState extends State<_Picker> {
  final _query = TextEditingController();
  bool _open = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _open,
          child: OutlinedButton.icon(
            key: const ValueKey('compare-buildings'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AonwColorTokens.brandLight,
              minimumSize: const Size(0, AonwSizes.minimumInteractive),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            icon: Icon(
              _open ? Icons.expand_less : Icons.compare_arrows_rounded,
            ),
            label: Text(l10n.productionPinBuilding),
            onPressed: () => setState(() => _open = !_open),
          ),
        ),
        if (_open) ..._choices(context),
      ],
    );
  }

  List<Widget> _choices(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final choices =
        widget.options
            .where(
              (option) => productionNameMatches(
                copy.target(option.target),
                _query.text,
              ),
            )
            .toList()
          ..sort(
            (a, b) => (a.blocker == null) == (b.blocker == null)
                ? copy.target(a.target).compareTo(copy.target(b.target))
                : a.blocker == null
                ? -1
                : 1,
          );
    return [
      if (widget.options.length > 6)
        ProductionCatalogSearch(
          controller: _query,
          onChanged: (_) => setState(() {}),
        ),
      if (choices.isEmpty)
        Text(
          copy.text(ProductionText.noSearchResults),
          style: AonwTextStyles.body,
        ),
      for (final option in choices) _choice(context, copy, option),
    ];
  }

  Widget _choice(
    BuildContext context,
    ProductionCopy copy,
    ProductionOptionView option,
  ) {
    final target = option.target as BuildingProductionTargetView;
    final locked = option.blocker != null;
    return TextButton(
      key: ValueKey('compare-building-${target.building}'),
      onPressed: () => widget.onSelect(target),
      style: TextButton.styleFrom(
        minimumSize: const Size(0, AonwSizes.minimumInteractive),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(copy.target(target), style: AonwTextStyles.bodyStrong),
            Text(
              locked
                  ? context.aonwL10n.productionButtonLocked
                  : copy.estimate(option.forecast),
              style: AonwTextStyles.bodySmall.copyWith(
                color: locked
                    ? AonwColorTokens.warning
                    : AonwColorTokens.scienceAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
