part of 'merchant_destination_picker.dart';

typedef _NamedDestination = ({
  MerchantDestinationOptionView option,
  String name,
  String? qualifier,
});

List<_NamedDestination> _namedDestinations(
  List<MerchantDestinationOptionView> destinations,
  List<CityView> cities,
  MapHexCoordinate? origin,
  AonwLocalizations l10n,
  _DestinationOrder order,
) {
  final byId = {for (final city in cities) city.id: city};
  final qualifiers = _qualifiers(
    [for (final option in destinations) ?byId[option.cityId]],
    origin,
    l10n,
  );
  final rows = <_NamedDestination>[
    for (final option in destinations)
      if (byId[option.cityId] case final city?)
        (option: option, name: city.name, qualifier: qualifiers[city.id]),
  ];
  rows.sort((a, b) {
    final comparison = switch (order) {
      _DestinationOrder.name => 0,
      _DestinationOrder.time => a.option.estimatedTurns.compareTo(
        b.option.estimatedTurns,
      ),
      _DestinationOrder.cost => a.option.totalCostUnits.compareTo(
        b.option.totalCostUnits,
      ),
    };
    if (comparison != 0) return comparison;
    final name = a.name.compareTo(b.name);
    if (name == 0 && a.qualifier != null && b.qualifier != null) {
      final label = a.qualifier!.compareTo(b.qualifier!);
      if (label != 0) return label;
    }
    return name == 0 ? a.option.cityId.compareTo(b.option.cityId) : name;
  });
  return rows;
}

/// Resolve homonyms before sorting so each choice keeps its spoken name.
Map<String, String> _qualifiers(
  List<CityView> cities,
  MapHexCoordinate? origin,
  AonwLocalizations l10n,
) {
  final names = <String, int>{};
  for (final city in cities) {
    names.update(city.name, (count) => count + 1, ifAbsent: () => 1);
  }
  final groups = <(String, String?), List<String>>{};
  for (final city in cities) {
    if (names[city.name] == 1) continue;
    final direction = origin == null
        ? null
        : locationDirection(l10n, origin, city.center);
    (groups[(city.name, direction)] ??= []).add(city.id);
  }
  final result = <String, String>{};
  for (final MapEntry(key: (_, direction), value: ids) in groups.entries) {
    ids.sort();
    for (final (index, id) in ids.indexed) {
      result[id] = [
        ?direction,
        if (ids.length > 1) l10n.locationOption(index + 1),
      ].join(' · ');
    }
  }
  return result;
}
