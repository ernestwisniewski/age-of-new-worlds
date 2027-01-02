import '../../artifacts/read_model/artifact_view.dart';
import '../../cities/read_model/city_view.dart';
import '../../diplomacy/read_model/diplomacy_event_view.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../research/read_model/research_discovery_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';
import '../../workers/read_model/worker_view.dart';
import 'map_feedback_view.dart';
import 'map_view.dart';
import 'pending_action_view.dart';
import 'player_economy_view.dart';
import 'player_victory_view.dart';
import 'visible_unit_view.dart';

export 'player_economy_view.dart';
export 'visible_unit_view.dart';

enum MatchTurnModeView { sequential, simultaneous }

enum MapFogVisibilityView { hidden, discovered, visible }

final class MapFogView {
  MapFogView({
    required this.enabled,
    required List<MapHexCoordinate> discoveredHexes,
    required List<MapHexCoordinate> visibleHexes,
    Map<MapHexCoordinate, MapResource> discoveredResources = const {},
  }) : discoveredHexes = List.unmodifiable(discoveredHexes),
       discoveredResources = Map.unmodifiable(discoveredResources),
       visibleHexes = List.unmodifiable(visibleHexes),
       _discoveredHexes = Set.unmodifiable(discoveredHexes),
       _visibleHexes = Set.unmodifiable(visibleHexes);

  factory MapFogView.disabled() => MapFogView(
    enabled: false,
    discoveredHexes: const [],
    visibleHexes: const [],
  );

  final bool enabled;
  final List<MapHexCoordinate> discoveredHexes;
  final List<MapHexCoordinate> visibleHexes;
  final Map<MapHexCoordinate, MapResource> discoveredResources;
  final Set<MapHexCoordinate> _discoveredHexes;
  final Set<MapHexCoordinate> _visibleHexes;

  MapFogVisibilityView visibilityAt(MapHexCoordinate coordinate) {
    if (!enabled || _visibleHexes.contains(coordinate)) {
      return MapFogVisibilityView.visible;
    }
    return _discoveredHexes.contains(coordinate)
        ? MapFogVisibilityView.discovered
        : MapFogVisibilityView.hidden;
  }
}

enum PlayerScienceYieldSourceKindView {
  cityScience,
  cityResearchProject,
  worldArtifact,
  worldWonder,
}

final class PlayerScienceYieldSourceView {
  const PlayerScienceYieldSourceView({
    required this.cityId,
    required this.amount,
    required this.kind,
  });

  final String cityId;
  final int amount;
  final PlayerScienceYieldSourceKindView kind;
}

enum PlayerTechnologyEraView {
  foundation,
  settlement,
  expansion,
  specialization,
  industry,
  strategy,
}

final class PlayerResearchSummaryView {
  PlayerResearchSummaryView({
    required this.dominantEra,
    required this.activeTechnologyId,
    required this.activeProgress,
    required this.activeEffectiveCost,
    required this.scienceOverflow,
    required this.sciencePerTurn,
    required Map<String, int> scienceByCityId,
    required List<PlayerScienceYieldSourceView> scienceSources,
  }) : scienceByCityId = Map.unmodifiable(scienceByCityId),
       scienceSources = List.unmodifiable(scienceSources);

  factory PlayerResearchSummaryView.empty() => PlayerResearchSummaryView(
    dominantEra: PlayerTechnologyEraView.foundation,
    activeTechnologyId: null,
    activeProgress: null,
    activeEffectiveCost: null,
    scienceOverflow: 0,
    sciencePerTurn: 0,
    scienceByCityId: const {},
    scienceSources: const [],
  );

  final PlayerTechnologyEraView dominantEra;
  final String? activeTechnologyId;
  final int? activeProgress;
  final int? activeEffectiveCost;
  final int scienceOverflow;
  final int sciencePerTurn;
  final Map<String, int> scienceByCityId;
  final List<PlayerScienceYieldSourceView> scienceSources;
}

enum MatchParticipantKindView { human, ai }

enum MatchParticipantCountryView {
  poland,
  ukraine,
  germany,
  france,
  unitedKingdom,
  italy,
  spain,
  netherlands,
  sweden,
  russia,
  unitedStates,
  canada,
  china,
  korea,
  japan,
  portugal,
  india,
  brazil,
  indonesia,
  mexico,
  turkey,
  saudiArabia,
  egypt,
  greece,
}

final class MatchParticipantView {
  const MatchParticipantView({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.country,
    required this.kind,
  });

  final String id;
  final String name;
  final int colorValue;
  final MatchParticipantCountryView country;
  final MatchParticipantKindView kind;
}

final class SessionStampView {
  const SessionStampView({
    required this.revision,
    required this.stateDigest,
    required this.mapHash,
    required this.rulesetHash,
  });

  final int revision;
  final String stateDigest;
  final String mapHash;
  final String rulesetHash;

  bool matches(SessionStampView other) =>
      revision == other.revision &&
      stateDigest == other.stateDigest &&
      mapHash == other.mapHash &&
      rulesetHash == other.rulesetHash;
}

final class PlayerMapView {
  PlayerMapView({
    required this.actorPlayerId,
    required this.stamp,
    required this.turnMode,
    required List<MatchParticipantView> participants,
    required this.fog,
    required this.economy,
    required this.research,
    required this.victory,
    required this.turnView,
    required this.diplomacy,
    required List<VisibleUnitView> units,
    List<MapFeedbackCueView> recentFeedback = const [],
    List<ResearchDiscoveryView> recentDiscoveries = const [],
    List<DiplomacyEventView> recentDiplomacyEvents = const [],
    List<CityView> cities = const [],
    List<WorldArtifactView> artifacts = const [],
    List<FieldImprovementView> fieldImprovements = const [],
    List<RoadView> roads = const [],
    this.cityFoundingDraft,
  }) : recentDiplomacyEvents = List.unmodifiable(recentDiplomacyEvents),
       recentDiscoveries = List.unmodifiable(recentDiscoveries),
       recentFeedback = List.unmodifiable(recentFeedback),
       participants = List.unmodifiable(participants),
       units = List.unmodifiable(units),
       cities = List.unmodifiable(cities),
       artifacts = List.unmodifiable(artifacts),
       fieldImprovements = List.unmodifiable(fieldImprovements),
       roads = List.unmodifiable(roads) {
    _indexUnits();
    _citiesByCoordinate = Map.unmodifiable({
      for (final city in cities) city.center: city,
    });
    _citiesById = Map.unmodifiable({for (final city in cities) city.id: city});
    _controlledCitiesById = Map.unmodifiable({
      for (final city in cities)
        if (city.ownerPlayerId == actorPlayerId) city.id: city,
    });
    final unitsById = {for (final unit in units) unit.id: unit};
    final citiesById = {for (final city in cities) city.id: city};
    _artifactsById = Map.unmodifiable({
      for (final artifact in artifacts) artifact.id: artifact,
    });
    _artifactsByCoordinate = _indexArtifactsByCoordinate(
      artifacts,
      unitsById,
      citiesById,
    );
    _fieldImprovementsByCoordinate = Map.unmodifiable({
      for (final improvement in fieldImprovements)
        improvement.coordinate: improvement,
    });
    _roadsByCoordinate = Map.unmodifiable({
      for (final road in roads) road.coordinate: road,
    });
  }

  void _indexUnits() {
    final byCoordinate = <MapHexCoordinate, List<VisibleUnitView>>{};
    final controlledById = <String, VisibleUnitView>{};
    for (final unit in units) {
      (byCoordinate[unit.coordinate] ??= []).add(unit);
      if (unit.ownerPlayerId == actorPlayerId) controlledById[unit.id] = unit;
    }
    _unitsByCoordinate = Map.unmodifiable({
      for (final entry in byCoordinate.entries)
        entry.key: List<VisibleUnitView>.unmodifiable(entry.value),
    });
    _controlledUnitsById = Map.unmodifiable(controlledById);
  }

  factory PlayerMapView.preview({
    required String actorPlayerId,
    required SessionStampView stamp,
    required int turn,
    required PendingActionView? pendingAction,
    required List<VisibleUnitView> units,
    MatchTurnModeView turnMode = MatchTurnModeView.sequential,
    GameOutcomeView? outcome,
    DiplomacyView diplomacy = const DiplomacyView.empty(),
    List<CityView> cities = const [],
    List<WorldArtifactView> artifacts = const [],
    List<FieldImprovementView> fieldImprovements = const [],
    List<RoadView> roads = const [],
    CityFoundingDraftView? cityFoundingDraft,
    bool canEndTurn = true,
    int actorColorValue = 0xff000000,
  }) => PlayerMapView(
    actorPlayerId: actorPlayerId,
    stamp: stamp,
    turnMode: turnMode,
    participants: [
      MatchParticipantView(
        id: actorPlayerId,
        name: actorPlayerId,
        colorValue: actorColorValue,
        country: MatchParticipantCountryView.poland,
        kind: MatchParticipantKindView.human,
      ),
    ],
    fog: MapFogView.disabled(),
    economy: PlayerEconomyView.empty(),
    research: PlayerResearchSummaryView.empty(),
    victory: PlayerVictoryView.empty(),
    turnView: RecipientTurnView(
      canEndTurn: canEndTurn,
      number: turn,
      ownState: RecipientTurnStateView.active,
      ownSubmitted: false,
      requiredSubmissionCount: 1,
      submittedCount: 0,
      pendingAction: pendingAction,
      outcome:
          outcome ??
          GameOutcomeView(
            condition: GameOutcomeConditionView.ongoing,
            winnerPlayerId: null,
            scoreByPlayerId: const {},
          ),
    ),
    diplomacy: diplomacy,
    units: units,
    cities: cities,
    artifacts: artifacts,
    fieldImprovements: fieldImprovements,
    roads: roads,
    cityFoundingDraft: cityFoundingDraft,
  );

  final String actorPlayerId;
  final SessionStampView stamp;
  final MatchTurnModeView turnMode;
  final List<MatchParticipantView> participants;
  final MapFogView fog;
  final PlayerEconomyView economy;
  final PlayerResearchSummaryView research;
  final PlayerVictoryView victory;
  final RecipientTurnView turnView;
  final DiplomacyView diplomacy;
  final List<VisibleUnitView> units;
  final List<MapFeedbackCueView> recentFeedback;
  final List<ResearchDiscoveryView> recentDiscoveries;
  final List<DiplomacyEventView> recentDiplomacyEvents;
  final List<CityView> cities;
  final List<WorldArtifactView> artifacts;
  final List<FieldImprovementView> fieldImprovements;
  final List<RoadView> roads;
  final CityFoundingDraftView? cityFoundingDraft;
  late final Map<MapHexCoordinate, List<VisibleUnitView>> _unitsByCoordinate;
  late final Map<String, VisibleUnitView> _controlledUnitsById;
  late final Map<MapHexCoordinate, CityView> _citiesByCoordinate;
  late final Map<String, CityView> _citiesById;
  late final Map<String, CityView> _controlledCitiesById;
  late final Map<String, WorldArtifactView> _artifactsById;
  late final Map<MapHexCoordinate, List<WorldArtifactView>>
  _artifactsByCoordinate;
  late final Map<MapHexCoordinate, FieldImprovementView>
  _fieldImprovementsByCoordinate;
  late final Map<MapHexCoordinate, RoadView> _roadsByCoordinate;
  // Ownership comes from the recipient projection, never from territory or
  // fog visibility. A visible damaged site can belong to another player.
  late final Map<MapHexCoordinate, FieldImprovementKind> damagedImprovements =
      Map.unmodifiable({
        for (final site in _fieldImprovementsByCoordinate.values)
          if (site.pillaged && site.ownedByRecipient)
            site.coordinate: site.improvement,
      });

  late final Set<MapHexCoordinate> damagedRoads = Set.unmodifiable({
    for (final road in _roadsByCoordinate.values)
      if (road.ownedDamage &&
          road.condition == TransportConditionView.pillaged &&
          road.network == null)
        road.coordinate,
  });

  int get turn => turnView.number;

  PendingActionView? get pendingAction => turnView.pendingAction;

  List<String> get diplomaticCounterpartPlayerIds => List.unmodifiable(
    diplomacy.relations.map((relation) => relation.counterpartPlayerId),
  );

  Iterable<VisibleUnitView> unitsAt(MapHexCoordinate coordinate) =>
      _unitsByCoordinate[coordinate] ?? const <VisibleUnitView>[];

  bool hasVisibleForeignTargetAt(MapHexCoordinate coordinate) {
    if (fog.visibilityAt(coordinate) != MapFogVisibilityView.visible) {
      return false;
    }
    for (final unit in unitsAt(coordinate)) {
      if (unit.ownerPlayerId != actorPlayerId) return true;
    }
    final city = cityAt(coordinate);
    return city != null && city.ownerPlayerId != actorPlayerId;
  }

  VisibleUnitView? controlledUnitAt(MapHexCoordinate coordinate) {
    for (final unit in unitsAt(coordinate)) {
      if (unit.ownerPlayerId == actorPlayerId) return unit;
    }
    return null;
  }

  late final Map<MapHexCoordinate, VisibleUnitView> repairWorkers =
      Map.unmodifiable({
        for (final unit in _controlledUnitsById.values)
          if (unit.workerJob case RoadConstructionJobView(
            repair: true,
            :final path,
          ) when path.isNotEmpty)
            path.last: unit,
      });

  late final Map<MapHexCoordinate, VisibleUnitView> stoppedRepairWorkers =
      Map.unmodifiable({
        for (final unit in _controlledUnitsById.values)
          if (visibleRepairStop(unit) case final stop?
              when damagedRoads.contains(stop.endpoint))
            stop.endpoint: unit,
      });

  late final Map<MapHexCoordinate, BypassStopView> repairStops =
      Map.unmodifiable(
        stoppedRepairWorkers.map(
          (site, unit) => MapEntry(site, unit.repairStop!),
        ),
      );

  VisibleUnitView? controlledUnitById(String unitId) =>
      _controlledUnitsById[unitId];

  VisibleUnitView? visibleUnitById(String unitId) {
    for (final unit in units) {
      if (unit.id == unitId) return unit;
    }
    return null;
  }

  CityView? cityAt(MapHexCoordinate coordinate) =>
      _citiesByCoordinate[coordinate];

  CityView? cityById(String cityId) => _citiesById[cityId];

  CityView? controlledCityById(String cityId) => _controlledCitiesById[cityId];

  WorldArtifactView? artifactById(String artifactId) =>
      _artifactsById[artifactId];

  Iterable<WorldArtifactView> artifactsAt(MapHexCoordinate coordinate) =>
      _artifactsByCoordinate[coordinate] ?? const <WorldArtifactView>[];

  bool hasDamagedImprovement(PlayerStrategicResourceDepositView deposit) =>
      deposit.improvement != null &&
      damagedImprovements[deposit.coordinate] == deposit.improvement;

  FieldImprovementView? fieldImprovementAt(MapHexCoordinate coordinate) =>
      _fieldImprovementsByCoordinate[coordinate];

  RoadView? roadAt(MapHexCoordinate coordinate) =>
      _roadsByCoordinate[coordinate];
}

extension BypassStopVisibility on PlayerMapView {
  /// Only the owner can inspect the stop on the current, idle worker.
  BypassStopView? visibleBypassStop(VisibleUnitView unit) =>
      _idleWorker(unit) ? unit.bypassStop : null;

  BypassStopView? visibleRepairStop(VisibleUnitView unit) =>
      _idleWorker(unit) ? unit.repairStop : null;

  bool _idleWorker(VisibleUnitView unit) {
    if (!identical(controlledUnitById(unit.id), unit) ||
        unit.kind != VisibleUnitKind.worker ||
        unit.posture != VisibleUnitPosture.active ||
        unit.workerJob != null ||
        unit.workerAssignment != null ||
        unit.queuedTarget != null ||
        fog.visibilityAt(unit.coordinate) != MapFogVisibilityView.visible) {
      return false;
    }
    return true;
  }
}

Map<MapHexCoordinate, List<WorldArtifactView>> _indexArtifactsByCoordinate(
  List<WorldArtifactView> artifacts,
  Map<String, VisibleUnitView> unitsById,
  Map<String, CityView> citiesById,
) {
  final byCoordinate = <MapHexCoordinate, List<WorldArtifactView>>{};
  for (final artifact in artifacts) {
    final coordinate = switch (artifact.location) {
      MapArtifactLocationView(:final coordinate) => coordinate,
      ExcavationArtifactLocationView(:final coordinate) => coordinate,
      CarriedArtifactLocationView(:final unitId) =>
        unitsById[unitId]?.coordinate,
      StoredArtifactLocationView(:final cityId) => citiesById[cityId]?.center,
    };
    if (coordinate != null) {
      (byCoordinate[coordinate] ??= []).add(artifact);
    }
  }
  return Map.unmodifiable({
    for (final entry in byCoordinate.entries)
      entry.key: List<WorldArtifactView>.unmodifiable(entry.value),
  });
}
