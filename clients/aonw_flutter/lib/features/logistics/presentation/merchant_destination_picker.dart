import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../l10n/l10n.dart';
import '../../cities/read_model/city_view.dart';
import '../application/unit_logistics_state.dart';
import '../read_model/unit_logistics_view.dart';
import 'merchant_destination_row.dart';
import 'unit_logistics_failure_messages.dart';

/// Named destinations and journey timing are facts from the logistics query.
final class MerchantDestinationPicker extends StatelessWidget {
  const MerchantDestinationPicker({
    required this.mode,
    required this.state,
    required this.cities,
    required this.enabled,
    required this.onDestination,
    this.compact = false,
    super.key,
  });

  final MerchantSelectionMode mode;
  final UnitLogisticsState state;
  final List<CityView> cities;
  final bool enabled;
  final ValueChanged<String> onDestination;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final rows = _namedDestinations(_destinations, cities, l10n);
    return Column(
      key: const ValueKey('merchant-destination-picker'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact) ..._instruction(l10n),
        ..._feedback(context),
        if (!state.loading && rows.isEmpty)
          Text(l10n.merchantText('empty'), style: AonwTextStyles.body),
        for (var index = 0; index < rows.length; index++) ...[
          if (index > 0) const SizedBox(height: AonwSpacing.xs),
          _destination(l10n, rows[index]),
        ],
      ],
    );
  }

  List<MerchantDestinationOptionView> get _destinations {
    final options = state.options;
    if (options == null) return const [];
    return mode == MerchantSelectionMode.tradeRoute
        ? options.merchantRouteDestinations
        : options.merchantTravelDestinations;
  }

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
        AonwProgressIndicator(
          key: const ValueKey('merchant-logistics-pending'),
          semanticLabel: l10n.unitActionLabel('executing'),
          compact: true,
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

  Widget _destination(AonwLocalizations l10n, _NamedDestination row) =>
      MerchantDestinationRow(
        key: ValueKey<(String, String, Object)>((
          'unit-logistics',
          mode == MerchantSelectionMode.tradeRoute
              ? 'merchantRoute'
              : 'merchantTravel',
          row.option.cityId,
        )),
        name: row.name,
        mode: mode,
        cost: _cost(
          l10n,
          NumberFormat('0.#', l10n.localeName),
          row.option,
          state.options!,
        ),
        eta: l10n.merchantDestinationEta(row.option.estimatedTurns),
        compact: compact,
        onPressed: _acceptsInput
            ? () => onDestination(row.option.cityId)
            : null,
      );

  bool get _acceptsInput =>
      enabled &&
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
    return compact
        ? l10n.merchantDestinationCostCompact(points)
        : l10n.merchantDestinationCost(points);
  }
}

typedef _NamedDestination = ({
  MerchantDestinationOptionView option,
  String name,
});

List<_NamedDestination> _namedDestinations(
  List<MerchantDestinationOptionView> destinations,
  List<CityView> cities,
  AonwLocalizations l10n,
) {
  final byId = {for (final city in cities) city.id: city};
  final names = <String, int>{};
  for (final destination in destinations) {
    final name = byId[destination.cityId]?.name;
    if (name != null) {
      names.update(name, (count) => count + 1, ifAbsent: () => 1);
    }
  }
  final rows = <_NamedDestination>[
    for (final option in destinations)
      if (byId[option.cityId] case final city?)
        (
          option: option,
          name: names[city.name]! > 1
              ? '${city.name} · ${l10n.hexLabel(city.center.col, city.center.row)}'
              : city.name,
        ),
  ];
  rows.sort((a, b) {
    final name = a.name.compareTo(b.name);
    return name == 0 ? a.option.cityId.compareTo(b.option.cityId) : name;
  });
  return rows;
}
