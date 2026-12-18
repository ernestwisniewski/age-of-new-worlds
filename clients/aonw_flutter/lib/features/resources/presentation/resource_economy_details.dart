part of 'resource_details.dart';

List<ResourceSection> _goldSections(
  PlayerMapView player,
  AonwLocalizations l10n,
) {
  final forecast = player.economy.forecast;
  final upkeep = forecast.upkeep;
  final owned = {
    for (final city in player.cities)
      if (city.ownerPlayerId == player.actorPlayerId) city.id,
  };
  ResourceLine source(PlayerGoldIncomeSourceView item) => ResourceLine(
    (
      label: _cityName(player, item.cityId, l10n),
      warning: false,
      value: signedResourceAmount(item.amount),
    ),
    amount: item.amount,
    cityId: owned.contains(item.cityId) ? item.cityId : null,
  );
  return [
    (
      title: l10n.technologyDetailsStatus,
      lines: [
        if (forecast.treasuryWarning != TreasuryWarningView.none)
          ResourceLine(
            _detail(
              l10n,
              'warning',
              l10n.resourceText(forecast.treasuryWarning.name),
            ),
          ),
        ResourceLine(_detail(l10n, 'treasury', forecast.treasury)),
        ResourceLine(
          _detail(l10n, 'income', forecast.grossIncome),
          amount: forecast.grossIncome,
        ),
        _amount(l10n, 'upkeep', -upkeep.total),
        _amount(l10n, 'netPerTurn', forecast.netPerTurn),
      ],
    ),
    (
      title: l10n.resourceText('sources'),
      lines: [
        ResourceLine(
          _detail(l10n, 'cityIncome', forecast.cityIncome),
          amount: forecast.cityIncome,
        ),
        ...forecast.citySources.map(source),
        ResourceLine(
          _detail(l10n, 'projectIncome', forecast.projectIncome),
          amount: forecast.projectIncome,
        ),
        ...forecast.projectSources.map(source),
      ],
    ),
    _upkeepSection(player, l10n),
  ];
}

ResourceSection _upkeepSection(PlayerMapView player, AonwLocalizations l10n) {
  final upkeep = player.economy.forecast.upkeep;
  return (
    title: l10n.resourceText('upkeep'),
    lines: [
      for (final item in upkeep.sources)
        ResourceLine((
          label:
              '${l10n.presentationName(item.kind.name)} ×${item.paidUnitCount}',
          warning: false,
          value: signedResourceAmount(-item.amount),
        ), amount: -item.amount),
      ResourceLine(_detail(l10n, 'freeUnits', upkeep.freeUnitCount)),
      ResourceLine(_detail(l10n, 'paidUnits', upkeep.paidUnitCount)),
      ResourceLine(_detail(l10n, 'nextWorker', upkeep.nextWorkerUpkeep)),
    ],
  );
}

List<ResourceSection> _stabilitySections(
  PlayerMapView player,
  AonwLocalizations l10n,
) {
  final value = player.economy.forecast.stability;
  return [
    (
      title: l10n.technologyDetailsStatus,
      lines: [
        ResourceLine(
          _detail(l10n, 'stability', l10n.resourceText(value.band.name)),
        ),
        _amount(l10n, 'totalSources', value.sourceTotal),
        _amount(l10n, 'totalCosts', -value.costTotal),
        _amount(l10n, 'relativeStanding', value.relativeStandingAdjustment),
        _amount(l10n, 'stability', value.effectiveNet),
      ],
    ),
    (
      title: l10n.resourceText('sources'),
      lines: [
        _amount(l10n, 'baseOrder', value.baseOrder),
        _amount(l10n, 'buildings', value.buildingSources),
        _amount(l10n, 'luxuries', value.luxurySources),
        _amount(l10n, 'technologies', value.technologySources),
        _amount(l10n, 'artifacts', value.artifactSources),
        _amount(l10n, 'wonders', value.wonderSources),
      ],
    ),
    (
      title: l10n.resourceText('totalCosts'),
      lines: [
        _amount(l10n, 'cities', -value.cityCost),
        _amount(l10n, 'population', -value.populationCost),
        _amount(l10n, 'cohesion', -value.cohesionCost),
        _amount(l10n, 'conqueredCities', -value.conqueredCityCost),
        _amount(l10n, 'warWeariness', -value.warWearinessCost),
        _amount(l10n, 'hegemony', -value.hegemonyTax),
      ],
    ),
  ];
}

List<ResourceDetail> _strategicDetails(
  PlayerMapView player,
  AonwLocalizations l10n,
) => [
  for (final resource in player.economy.strategicResourceShortages)
    _detail(l10n, 'shortage', l10n.presentationName(resource.name)),
  for (final stock in player.economy.strategicResourceStockpile)
    (
      label:
          '${l10n.presentationName(stock.resource.name)} · ${l10n.resourceText('stockpile')}',
      warning: false,
      value: '${stock.amount}',
    ),
  for (final output in player.economy.strategicResourceOutput)
    (
      label:
          '${l10n.presentationName(output.resource.name)} · ${l10n.resourceText('output')}',
      warning: false,
      value: signedResourceAmount(output.amount),
    ),
  for (final source in player.economy.strategicResourceSources)
    (
      label:
          '${_cityName(player, source.cityId, l10n)} · ${l10n.presentationName(source.improvement.name)} · ${l10n.presentationName(source.resource.name)}',
      warning: false,
      value: signedResourceAmount(source.amountPerTurn),
    ),
];
