import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../l10n/l10n.dart';
import '../../cities/read_model/city_view.dart';
import '../../map/presentation/location_direction.dart';
import '../../map/read_model/map_view.dart';
import '../application/unit_logistics_state.dart';
import '../read_model/unit_logistics_view.dart';
import 'merchant_destination_row.dart';
import 'unit_logistics_failure_messages.dart';

part 'merchant_destination_order.dart';

/// Named destinations and journey timing are facts from the logistics query.
final class MerchantDestinationPicker extends StatefulWidget {
  const MerchantDestinationPicker({
    required this.mode,
    required this.state,
    required this.cities,
    required this.enabled,
    required this.onDestination,
    this.origin,
    this.compact = false,
    super.key,
  });

  final MerchantSelectionMode mode;
  final UnitLogisticsState state;
  final List<CityView> cities;
  final MapHexCoordinate? origin;
  final bool enabled;
  final ValueChanged<String> onDestination;
  final bool compact;

  @override
  State<MerchantDestinationPicker> createState() =>
      _MerchantDestinationPickerState();
}

enum _DestinationOrder { name, time, cost }

final class _MerchantDestinationPickerState
    extends State<MerchantDestinationPicker> {
  var _order = _DestinationOrder.name;

  UnitLogisticsState get state => widget.state;
  MerchantSelectionMode get mode => widget.mode;

  @override
  void didUpdateWidget(MerchantDestinationPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != mode ||
        oldWidget.state.unitId != state.unitId ||
        oldWidget.state.merchantSelection != state.merchantSelection) {
      _order = _DestinationOrder.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final rows = _namedDestinations(
      _destinations,
      widget.cities,
      widget.origin,
      l10n,
      _order,
    );
    final format = NumberFormat('0.#', l10n.localeName);
    return Column(
      key: const ValueKey('merchant-destination-picker'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.compact) ..._instruction(l10n),
        ..._feedback(context),
        if (rows.length > 1 && _canCompare(rows)) ...[
          _sortControl(l10n),
          const SizedBox(height: AonwSpacing.xs),
        ],
        if (!state.loading && state.failure == null && rows.isEmpty)
          Text(l10n.merchantText('empty'), style: AonwTextStyles.body),
        for (var index = 0; index < rows.length; index++) ...[
          if (index > 0) const SizedBox(height: AonwSpacing.xs),
          _destination(l10n, rows[index], format),
        ],
      ],
    );
  }

  List<MerchantDestinationOptionView> get _destinations {
    final options = state.options;
    if (options == null || options.unitId != state.unitId) return const [];
    return mode == MerchantSelectionMode.tradeRoute
        ? options.merchantRouteDestinations
        : options.merchantTravelDestinations;
  }

  bool _canCompare(List<_NamedDestination> rows) {
    final first = rows.first.option;
    return rows.any(
      (row) =>
          row.option.totalCostUnits != first.totalCostUnits ||
          row.option.estimatedTurns != first.estimatedTurns,
    );
  }

  Widget _sortControl(AonwLocalizations l10n) => Row(
    children: [
      Tooltip(
        message: l10n.cityProductionSortLabel,
        child: const Icon(Icons.sort, size: 20, color: AonwColorTokens.brand),
      ),
      const SizedBox(width: AonwSpacing.sm),
      Expanded(
        child: DropdownButtonHideUnderline(
          child: DropdownButton<_DestinationOrder>(
            key: const ValueKey('merchant-destination-sort'),
            value: _order,
            isExpanded: true,
            itemHeight: null,
            menuMaxHeight: MediaQuery.sizeOf(context).height * 0.7,
            dropdownColor: AonwColorTokens.surface,
            borderRadius: BorderRadius.circular(AonwRadii.button),
            iconEnabledColor: AonwColorTokens.brand,
            style: AonwTextStyles.bodyStrong,
            items: [
              for (final (order, label) in [
                (_DestinationOrder.name, l10n.merchantText('sortName')),
                (_DestinationOrder.time, l10n.merchantText('sortTime')),
                (_DestinationOrder.cost, l10n.merchantText('sortCost')),
              ])
                DropdownMenuItem(value: order, child: Text(label)),
            ],
            onChanged: _acceptsInput
                ? (order) {
                    if (order != null) setState(() => _order = order);
                  }
                : null,
          ),
        ),
      ),
    ],
  );

  List<Widget> _instruction(AonwLocalizations l10n) => [
    Text(
      l10n.merchantText(
        mode == MerchantSelectionMode.tradeRoute
            ? 'routeInstruction'
            : 'travelInstruction',
      ),
      key: const ValueKey('merchant-selection-instruction'),
      style: AonwTextStyles.body,
    ),
    const SizedBox(height: AonwSpacing.md),
  ];

  List<Widget> _feedback(BuildContext context) {
    final l10n = context.aonwL10n;
    return [
      if (state.loading)
        AonwProgressIndicator(
          semanticLabel: l10n.unitActionLabel('logisticsLoading'),
          compact: true,
        ),
      if (state.commandPending)
        Center(
          child: AonwProgressIndicator(
            key: const ValueKey('merchant-logistics-pending'),
            semanticLabel: l10n.unitActionLabel('executing'),
            compact: true,
          ),
        ),
      if (state.failure case final failure?)
        Padding(
          padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
          child: Text(
            unitLogisticsFailureMessage(l10n, failure),
            key: const ValueKey('merchant-logistics-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ];
  }

  String? get _pendingCityId {
    final action = state.inFlightAction;
    if (action?.unitId != state.unitId) return null;
    return switch ((mode, action)) {
      (
        MerchantSelectionMode.tradeRoute,
        AssignMerchantRouteActionView(:final destinationCityId),
      ) ||
      (
        MerchantSelectionMode.travelToCity,
        MoveMerchantToCityActionView(:final destinationCityId),
      ) => destinationCityId,
      _ => null,
    };
  }

  Widget _destination(
    AonwLocalizations l10n,
    _NamedDestination row,
    NumberFormat format,
  ) {
    // Keep callbacks bound to the intent that produced this row.
    final select = widget.onDestination;
    return MerchantDestinationRow(
      key: ValueKey<(String, String, Object)>((
        'unit-logistics',
        mode == MerchantSelectionMode.tradeRoute
            ? 'merchantRoute'
            : 'merchantTravel',
        row.option.cityId,
      )),
      cityName: row.name,
      qualifier: row.qualifier,
      pending: _pendingCityId == row.option.cityId,
      mode: mode,
      cost: _cost(l10n, format, row.option, state.options!),
      eta: l10n.merchantDestinationEta(row.option.estimatedTurns),
      compact: widget.compact,
      onPressed: _acceptsInput ? () => select(row.option.cityId) : null,
    );
  }

  bool get _acceptsInput =>
      widget.enabled &&
      !state.commandPending &&
      !state.loading &&
      state.failure == null;

  String _cost(
    AonwLocalizations l10n,
    NumberFormat format,
    MerchantDestinationOptionView option,
    UnitLogisticsOptionsView options,
  ) {
    final points = format.format(
      option.totalCostUnits / options.movementUnitsPerPoint,
    );
    return widget.compact
        ? l10n.merchantDestinationCostCompact(points)
        : l10n.merchantDestinationCost(points);
  }
}
