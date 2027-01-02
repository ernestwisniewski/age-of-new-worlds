part of 'resource_details.dart';

/// The HUD summarizes only disclosed balances. The full economy dialog also
/// shows inactive resources, individual trade agreements and known partners.
List<ResourceSection> _strategicSections(
  PlayerMapView player,
  AonwLocalizations l10n,
) {
  final inventory = player.economy.strategicResourceInventory;
  final cities = {
    for (final city in player.cities)
      if (city.ownerPlayerId == player.actorPlayerId) city.id: city,
  };
  final sources = _sources(player, cities, l10n);
  final allocations = _allocations(inventory, cities, l10n);
  return [
    (
      title: l10n.resourceInventoryText('resources'),
      lines: [
        for (final resource in player.economy.strategicResourceShortages)
          ResourceLine((
            label: l10n.resourceText('shortage'),
            value: l10n.presentationName(resource.name),
            warning: true,
          )),
        for (final row in inventory.balances) ..._balanceLines(row, l10n),
      ],
    ),
    if (sources.isNotEmpty)
      (title: l10n.resourceInventoryText('sources'), lines: sources),
    if (allocations.isNotEmpty)
      (title: l10n.resourceInventoryText('allocations'), lines: allocations),
  ];
}

List<ResourceLine> _sources(
  PlayerMapView player,
  Map<String, CityView> cities,
  AonwLocalizations l10n,
) => [
  for (final source in player.economy.strategicResourceInventory.deposits)
    if (cities[source.cityId] case final city?)
      ResourceLine(
        (
          label: [
            city.name,
            l10n.presentationName(source.resource.name),
            if (player.hasDamagedImprovement(source))
              l10n.improvementDamageStatus,
          ].join(' · '),
          value: source.amountPerTurn == null
              ? locationDirection(l10n, city.center, source.coordinate)
              : signedResourceAmount(source.amountPerTurn!),
          warning: player.hasDamagedImprovement(source),
        ),
        amount: source.amountPerTurn,
        cityId: source.cityId,
      ),
];

List<ResourceLine> _allocations(
  PlayerStrategicResourceInventoryView inventory,
  Map<String, CityView> cities,
  AonwLocalizations l10n,
) => [
  for (final allocation in inventory.allocations)
    if (cities[allocation.cityId] case final city?)
      ResourceLine(
        (
          label:
              '${city.name} · ${l10n.presentationName(allocation.resource.name)}',
          value: '×${allocation.amount}',
          warning: false,
        ),
        amount: allocation.amount,
        cityId: allocation.cityId,
      ),
];

List<ResourceLine> _balanceLines(
  PlayerStrategicResourceBalanceView row,
  AonwLocalizations l10n,
) {
  final name = l10n.presentationName(row.resource.name);
  ResourceLine line(String label, String value, int amount) => ResourceLine((
    label: label,
    value: value,
    warning: row.shortage,
  ), amount: amount);

  return [
    if (row.stockpiled) ...[
      if (row.storedTotal > 0)
        line(
          '$name · ${l10n.resourceInventoryText('stored')}',
          '${row.storedTotal}',
          row.storedTotal,
        ),
      if (row.controlledDeposits > 0)
        line(
          '$name · ${l10n.resourceInventoryText('controlled')}',
          '×${row.controlledDeposits}',
          row.controlledDeposits,
        ),
    ] else if (row.available > 0)
      line(name, '×${row.available}', row.available),
    if (row.fuelLimited)
      ResourceLine((
        label: name,
        value: l10n.resourceInventoryText('fuelLimited'),
        warning: true,
      )),
    if (row.unitUpkeep case final upkeep?)
      for (final item in upkeep.metrics(l10n))
        ResourceLine((
          label: '$name · ${l10n.resourceInventoryText(item.key)}',
          value: item.value,
          warning: item.warning,
        )),
    if (row.netPerTurn != 0 || row.unitUpkeep != null)
      line(
        '$name · ${l10n.resourceInventoryText('net')}',
        signedResourceAmount(row.netPerTurn),
        row.netPerTurn,
      ),
  ];
}
