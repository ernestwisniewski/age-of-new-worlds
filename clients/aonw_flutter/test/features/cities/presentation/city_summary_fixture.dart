import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

const summaryOwner = MatchParticipantView(
  id: 'owner-id',
  name: 'Ada',
  colorValue: 0xFF78B4DF,
  country: MatchParticipantCountryView.poland,
  kind: MatchParticipantKindView.human,
);

CityView summaryCity({bool owned = true, int population = 10}) => CityView(
  id: 'preview-city',
  ownerPlayerId: summaryOwner.id,
  name: 'Riverwatch',
  center: (col: 3, row: 2),
  visibleControlledHexes: const [(col: 3, row: 2), (col: 3, row: 3)],
  hitPoints: 17,
  ownedDetails: owned
      ? OwnedCityDetailsView(
          population: population,
          storedFood: 3,
          maxHexes: 4,
          territoryRadius: 2,
          workedHexes: const [],
          preferredExpansionHex: null,
          buildings: const ['granary', 'library', 'workshop'],
          wonders: const ['greatLibrary'],
          specialization: 'science',
        )
      : null,
);
