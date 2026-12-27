import 'dart:math' show max, min;

import '../../cities/read_model/city_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../map/read_model/player_victory_view.dart';
import '../../research/read_model/research_view.dart';

enum ObjectiveTask {
  chooseResearch,
  foundCapital,
  exploreNearby,
  queueWorker,
  improveFirstHex,
  foundSecondCity,
  buildFirstBuilding,
  improveThreeHexes,
  foundThirdCity,
  exploreRegion,
  buildCombatForce,
  raiseStability,
  holdDomination,
  breakDominationHold,
  holdScoreLead,
  overtakeScoreLeader,
  secureMapObjective,
  breakMapObjectiveHold,
}

final class ActiveObjective {
  const ActiveObjective(this.task, this.current, this.target, {this.site});

  final ObjectiveTask task;
  final int current;
  final int target;
  final MapObjectiveView? site;

  String get progress => '${current.clamp(0, target)}/$target';
}

/// The archived HUD reserves its first slot for an urgent strategic goal.
/// The other slots are suggestions, independent of authored victory rewards.
List<ActiveObjective> activeObjectives({
  required PlayerMapView player,
  required List<MapObjectiveView> sites,
  required int mapTileCount,
  ResearchOptionsView? research,
}) {
  if (player.actorPlayerId.isEmpty || player.turnView.outcome.isTerminal) {
    return const [];
  }
  final strategic = _strategic(player, sites);
  return [
    ?strategic,
    ..._development(
      player,
      research,
      mapTileCount,
    ).take(strategic == null ? 3 : 2),
  ];
}

Iterable<ActiveObjective> _development(
  PlayerMapView player,
  ResearchOptionsView? research,
  int mapTileCount,
) sync* {
  final actor = player.actorPlayerId;
  final cities = player.cities.where((c) => c.ownerPlayerId == actor).toList();
  final units = player.units.where((u) => u.ownerPlayerId == actor);
  final pace = _goalScale(player.victory);
  final exploration = _exploration(player.fog, mapTileCount, pace);

  if (_needsResearch(player, research)) {
    yield const ActiveObjective(ObjectiveTask.chooseResearch, 0, 1);
  }
  if (cities.isEmpty) {
    yield const ActiveObjective(ObjectiveTask.foundCapital, 0, 1);
  }
  if (exploration?.task == ObjectiveTask.exploreNearby) yield exploration!;
  if (cities.isNotEmpty) {
    final hasWorker = units.any((unit) => unit.kind == VisibleUnitKind.worker);
    yield* _cityGoals(player, cities, hasWorker: hasWorker);
  }
  if (exploration?.task == ObjectiveTask.exploreRegion) yield exploration!;
  if (cities.isEmpty) return;
  final force = units.where(_countsTowardForce).length;
  final target = (3 * pace).ceil();
  if (force < target) {
    yield ActiveObjective(ObjectiveTask.buildCombatForce, force, target);
  }
  if (player.economy.forecast.stability.effectiveNet < 0) {
    yield const ActiveObjective(ObjectiveTask.raiseStability, 0, 1);
  }
}

ActiveObjective? _exploration(MapFogView fog, int mapTileCount, double pace) {
  if (!fog.enabled) return null;
  final explored = fog.discoveredHexes.length;
  final nearby = min(mapTileCount, (28 * pace).ceil());
  if (explored < nearby) {
    return ActiveObjective(ObjectiveTask.exploreNearby, explored, nearby);
  }
  final region = min(mapTileCount, (70 * pace).ceil());
  if (explored >= region) return null;
  return ActiveObjective(ObjectiveTask.exploreRegion, explored, region);
}

bool _needsResearch(PlayerMapView player, ResearchOptionsView? options) {
  if (player.research.activeTechnologyId != null ||
      player.research.dominantEra != PlayerTechnologyEraView.foundation ||
      player.recentDiscoveries.isNotEmpty) {
    return false;
  }
  if (options == null || !_matches(player, options)) return player.turn == 1;
  return options.activeTechnology == null &&
      !options.options.any(
        (o) => o.availability == TechnologyAvailabilityView.unlocked,
      );
}

bool _matches(PlayerMapView player, ResearchOptionsView options) =>
    options.playerId == player.actorPlayerId &&
    options.stamp.revision == player.stamp.revision &&
    options.stamp.stateDigest == player.stamp.stateDigest &&
    options.stamp.mapHash == player.stamp.mapHash &&
    options.stamp.rulesetHash == player.stamp.rulesetHash;

// Only recognize the standard presets by their disclosed rule values.
// Custom games use the unscaled guidance targets.
double _goalScale(PlayerVictoryView rules) => switch ((
  rules.turnLimit,
  rules.dominationRequiredControlPercent,
  rules.dominationRequiredHoldTurns,
)) {
  (120, 45, 10) => 0.85,
  (180, 47, 12) => 0.92,
  _ => 1,
};

bool _queuesWorker(CityView city) {
  final queue = city.ownedDetails?.productionQueue;
  return queue?.targetKind == 'unit' && queue?.target == 'worker';
}

bool _countsTowardForce(VisibleUnitView unit) => switch (unit.kind) {
  VisibleUnitKind.settler ||
  VisibleUnitKind.worker ||
  VisibleUnitKind.scout => false,
  _ => true,
};

Iterable<ActiveObjective> _cityGoals(
  PlayerMapView player,
  List<CityView> cities, {
  required bool hasWorker,
}) sync* {
  final work = _workerGoal(player, cities, hasWorker);
  if (work != null && work.task != ObjectiveTask.improveThreeHexes) yield work;
  if (cities.length < 2) {
    yield ActiveObjective(ObjectiveTask.foundSecondCity, cities.length, 2);
  }
  if (cities.every((city) => city.ownedDetails?.buildings.isEmpty == true)) {
    yield const ActiveObjective(ObjectiveTask.buildFirstBuilding, 0, 1);
  }
  if (work?.task == ObjectiveTask.improveThreeHexes) yield work!;
  if (cities.length == 2) {
    yield ActiveObjective(ObjectiveTask.foundThirdCity, cities.length, 3);
  }
}

ActiveObjective? _workerGoal(
  PlayerMapView player,
  List<CityView> cities,
  bool hasWorker,
) {
  // The projection exposes controlled hexes but no historical builder IDs.
  final improved = cities
      .expand((city) => city.visibleControlledHexes)
      .where((hex) => player.fieldImprovementAt(hex) != null)
      .toSet()
      .length;
  if (improved >= 3) return null;
  if (!hasWorker) {
    return cities.any(_queuesWorker)
        ? null
        : const ActiveObjective(ObjectiveTask.queueWorker, 0, 1);
  }
  return improved == 0
      ? const ActiveObjective(ObjectiveTask.improveFirstHex, 0, 1)
      : ActiveObjective(ObjectiveTask.improveThreeHexes, improved, 3);
}

ActiveObjective? _strategic(
  PlayerMapView player,
  List<MapObjectiveView> sites,
) {
  final victory = player.victory;
  final actor = player.actorPlayerId;
  final hold = _domination(actor, victory);
  final score = _score(actor, victory);
  if (hold != null) {
    if (score != null && hold.target - hold.current > victory.remainingTurns!) {
      return score;
    }
    return hold;
  }
  return score ?? _site(actor, victory.mapObjectives, sites);
}

ActiveObjective? _domination(String actor, PlayerVictoryView victory) {
  if (!victory.dominationEnabled) return null;
  final required = victory.dominationRequiredHoldTurns;
  var rival = 0;
  for (final entry in victory.domination) {
    if (entry.holdTurns <= 0) continue;
    if (entry.playerId == actor) {
      return ActiveObjective(
        ObjectiveTask.holdDomination,
        entry.holdTurns,
        required,
      );
    }
    rival = max(rival, entry.holdTurns);
  }
  return rival > 0
      ? ActiveObjective(ObjectiveTask.breakDominationHold, rival, required)
      : null;
}

ActiveObjective? _score(String actor, PlayerVictoryView victory) {
  const window = 5;
  final turns = victory.remainingTurns;
  final scores = victory.scoreByPlayerId;
  final own = scores[actor];
  if (!victory.scoreFallbackEnabled ||
      turns == null ||
      turns > window ||
      own == null) {
    return null;
  }
  final leader = scores.values.reduce(max);
  if (own == leader && scores.values.where((s) => s == leader).length == 1) {
    return ActiveObjective(ObjectiveTask.holdScoreLead, window - turns, window);
  }
  return ActiveObjective(ObjectiveTask.overtakeScoreLeader, own, leader + 1);
}

ActiveObjective? _site(
  String actor,
  List<MapObjectiveProgressView> progress,
  List<MapObjectiveView> sites,
) {
  if (progress.isEmpty) return null;
  final byId = {for (final site in sites) site.id: site};
  ActiveObjective? best;
  for (final item in progress.where(_holding)) {
    final site = byId[item.objectiveId];
    // On the turn of occupation the engine reports control with zero ticks.
    if (site == null || item.holdTurns >= site.requiredHoldTurns) continue;
    final candidate = ActiveObjective(
      item.controllerPlayerId == actor
          ? ObjectiveTask.secureMapObjective
          : ObjectiveTask.breakMapObjectiveHold,
      item.holdTurns,
      site.requiredHoldTurns,
      site: site,
    );
    if (best == null || _preferSite(candidate, best)) best = candidate;
  }
  return best;
}

bool _preferSite(ActiveObjective next, ActiveObjective current) {
  final left = next.target - next.current;
  final other = current.target - current.current;
  if (left != other) return left < other;
  if (next.task != current.task) {
    return next.task == ObjectiveTask.breakMapObjectiveHold;
  }
  final a = next.site!;
  final b = current.site!;
  if (a.victoryPoints != b.victoryPoints) {
    return a.victoryPoints > b.victoryPoints;
  }
  if (a.goldPerTurn != b.goldPerTurn) return a.goldPerTurn > b.goldPerTurn;
  return a.id.compareTo(b.id) < 0;
}

bool _holding(MapObjectiveProgressView item) =>
    item.status == MapObjectiveStatusView.holding &&
    item.controllerPlayerId != null;
