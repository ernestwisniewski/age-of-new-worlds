import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';

typedef FuelActions = ({
  VoidCallback? inspectDeposit,
  VoidCallback? negotiateImport,
});

extension FuelForecast on StrategicResourceUpkeepView {
  /// Both inventory surfaces show the same engine forecast. Production
  /// reservations and trade flows are already accounted for by the engine.
  List<({String key, String value, bool warning})> metrics(
    AonwLocalizations l10n,
  ) => [
    (key: 'tankDemand', value: '-$perTurn', warning: false),
    (
      key: 'fuelCoverage',
      value: switch (turnsCovered) {
        null => l10n.resourceInventoryText('sustained'),
        final turns => l10n.turnCountLabel(turns),
      },
      warning: shortfall > 0,
    ),
    if (shortfall > 0)
      (key: 'fuelShortfall', value: '$shortfall', warning: true),
  ];
}

extension FuelBalance on PlayerStrategicResourceBalanceView {
  int get fuelShortfall => unitUpkeep?.shortfall ?? 0;
  bool get fuelLimited => unitUpkeep?.movementPenaltyUnits == 2;
  bool get hasFuelWarning => fuelLimited || fuelShortfall > 0;

  List<String> fuelWarnings(AonwLocalizations l10n) => [
    if (fuelLimited) l10n.resourceInventoryText('fuelLimited'),
    if (fuelShortfall > 0) l10n.resourceInventoryFuelGap(fuelShortfall),
  ];
}

extension StrategicResourceWarnings on PlayerEconomyView {
  bool get hasResourceWarning =>
      strategicResourceShortages.isNotEmpty ||
      strategicResourceInventory.balances.any((row) => row.hasFuelWarning);

  String? resourceWarning(AonwLocalizations l10n) {
    if (!hasResourceWarning) return null;
    final production = strategicResourceShortages.map(
      (resource) => l10n.presentationName(resource.name),
    );
    return [
      if (production.isNotEmpty)
        '${l10n.resourceText('shortage')}: ${production.join(', ')}',
      for (final row in strategicResourceInventory.balances)
        ...row.fuelWarnings(l10n),
    ].join(' · ');
  }
}
