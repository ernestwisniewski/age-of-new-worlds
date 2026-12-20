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
  ResourceLine source(PlayerGoldIncomeSourceView item, {bool project = false}) {
    final city = _cityName(player, item.cityId, l10n);
    return ResourceLine(
      (
        label: project ? '$city: ${l10n.resourceText('wealth')}' : city,
        warning: false,
        value: signedResourceAmount(item.amount),
      ),
      amount: item.amount,
      cityId: owned.contains(item.cityId) ? item.cityId : null,
    );
  }

  return [
    (
      title: l10n.resourceText('summary'),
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
        _amount(l10n, 'cityIncome', forecast.cityIncome),
        if (forecast.projectIncome != 0 || forecast.projectSources.isNotEmpty)
          _amount(l10n, 'projects', forecast.projectIncome),
        _amount(l10n, 'upkeep', -upkeep.total),
        _amount(l10n, 'netPerTurn', forecast.netPerTurn),
        ResourceLine(_detail(l10n, 'income', forecast.grossIncome)),
      ],
    ),
    (
      title: l10n.resourceText('cities'),
      lines: [for (final item in forecast.citySources) source(item)],
    ),
    if (forecast.projectSources.isNotEmpty)
      (
        title: l10n.resourceText('projects'),
        lines: [
          for (final item in forecast.projectSources)
            source(item, project: true),
        ],
      ),
    _upkeepSection(player, l10n),
  ];
}

ResourceSection _upkeepSection(PlayerMapView player, AonwLocalizations l10n) {
  final upkeep = player.economy.forecast.upkeep;
  return (
    title: l10n.unitsSection,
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
      ResourceLine(
        _detail(
          l10n,
          'nextWorker',
          upkeep.nextWorkerUpkeep == 0
              ? '0'
              : l10n.resourceBreakdownNextWorkerUpkeepValue(
                  upkeep.nextWorkerUpkeep,
                ),
        ),
        amount: -upkeep.nextWorkerUpkeep,
      ),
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
      title: l10n.resourceText('summary'),
      lines: [
        ResourceLine(_detail(l10n, 'band', l10n.resourceText(value.band.name))),
        _amount(l10n, 'sources', value.sourceTotal),
        _amount(l10n, 'costs', -value.costTotal),
        if (value.relativeStandingAdjustment != 0)
          _amount(l10n, 'relativeStanding', value.relativeStandingAdjustment),
        _amount(l10n, 'netStability', value.effectiveNet),
      ],
    ),
    (
      title: l10n.resourceText('sources'),
      lines: [
        _amount(l10n, 'baseOrder', value.baseOrder),
        if (value.buildingSources != 0)
          _amount(l10n, 'buildings', value.buildingSources),
        if (value.luxurySources != 0)
          _amount(l10n, 'luxuries', value.luxurySources),
        if (value.technologySources != 0)
          _amount(l10n, 'technologies', value.technologySources),
        if (value.artifactSources != 0)
          _amount(l10n, 'artifacts', value.artifactSources),
        if (value.wonderSources != 0)
          _amount(l10n, 'wonders', value.wonderSources),
      ],
    ),
    (
      title: l10n.resourceText('costs'),
      lines: [
        _amount(l10n, 'empireSize', -value.cityCost),
        _amount(l10n, 'population', -value.populationCost),
        _amount(l10n, 'frontier', -value.cohesionCost),
        _amount(l10n, 'conqueredCities', -value.conqueredCityCost),
        _amount(l10n, 'warWeariness', -value.warWearinessCost),
        _amount(l10n, 'hegemonyPressure', -value.hegemonyTax),
      ],
    ),
  ];
}
