import 'dart:convert';
import 'dart:io';

import 'package:aonw/game/application/ports/new_game_request.dart';
import 'package:aonw/game/infrastructure/persistence/initial_game_snapshot_factory.dart';
import 'package:aonw_core/ai/simulation/economy_simulation_command_staleness.dart';
import 'package:aonw_core/ai/simulation/simulation_game_engine_adapter.dart';
import 'package:aonw_core/domain.dart';

const maps = [
  ('aonw2_starter', 2, 1001),
  ('dravonia', 4, 1002),
  ('myranth', 3, 1003),
  ('terenos', 3, 1004),
  ('verdantia', 4, 1005),
];
const countries = [
  PlayerCountry.poland,
  PlayerCountry.germany,
  PlayerCountry.ukraine,
  PlayerCountry.france,
];

void main(List<String> args) {
  if (args.isEmpty) {
    throw ArgumentError(
      'Expected the archived repository path and optional seeds.',
    );
  }
  final root = args.first;
  final seeds = args.skip(1).map(int.parse).toSet();
  for (final seed in seeds) {
    if (!maps.any((map) => seed == map.$3 || seed == map.$3 + 100)) {
      throw ArgumentError.value(seed, 'seed', 'Unrecognized reference seed');
    }
  }
  for (final offset in [0, 100]) {
    for (final simultaneous in [true, false]) {
      for (final (name, count, seed) in maps) {
        if (seeds.isNotEmpty && !seeds.contains(seed + offset)) continue;
        final map = WorldMapCodec.fromJson(
          File('$root/content/maps/$name/map.json').readAsStringSync(),
        );
        stdout.writeln(
          jsonEncode(_Match(map, count, seed + offset, simultaneous).play()),
        );
      }
    }
  }
}

// Use the original local game factory for seeded starts, resources and artifacts.
final class _Match {
  _Match(WorldMap base, int count, this.seed, this.simultaneous) {
    players = [
      for (var i = 0; i < count; i++)
        Player.forIndex(
          i,
          country: countries[i],
          kind: PlayerKind.ai,
          ai: AiPlayer(strategyId: AiStrategyId.utility, seed: 10000 + i),
        ).copyWith(id: 'player-${i + 1}'),
    ];
    ids = [for (final p in players) p.id];

    rules = GameRuleset.defaults.copyWith(paceBalance: match.paceBalance);
    name = base.mapName!;
    snapshot = createInitialGameSnapshot(
      id: 'reference-$seed',
      now: DateTime.utc(1970),
      startPositionSeed: seed,
      request: NewGameRequest(
        name: name,
        mapName: name,
        mapSource: MapSource.asset,
        mapData: base,
        gameMode: simultaneous ? GameMode.multiplayer : GameMode.hotSeat,
        matchRules: match,
        players: players,
      ),
    ).snapshot;
    map = snapshot.domain.initialResourceDistribution.applyTo(base);
  }

  final int seed;
  final bool simultaneous;
  final match = MatchRules.forGameLength(GameLengthConfig.normal90);
  late final String name;
  late final List<Player> players;
  late final List<String> ids;
  late final WorldMap map;
  late final GameRuleset rules;
  late CanonicalGameSnapshot snapshot;
  final plans = <String, StrategicPlan>{};
  final hostiles = <String, Map<String, int>>{};
  final samples = <String, List<int>>{};
  final rejected = <String, int>{};
  var accepted = 0;
  var skipped = 0;

  Map<String, Object?> play() {
    final start = snapshot.domain.turn;
    var outcome = GameOutcome.ongoing;
    for (var round = 1; round <= match.gameLength.turnLimit!; round++) {
      final turn = snapshot.domain.turn;
      _playRound(turn);
      final state = snapshot.domain;
      if (state.turn != turn + 1) {
        throw StateError('$name/$seed stalled at $turn');
      }
      outcome = const GameOutcomeDetector().evaluateCanonical(
        state: state,
        mapData: map,
      );
      if (outcome.finished || const {15, 30, 90, 180}.contains(round)) {
        samples['$round'] = [state.cities.length, state.units.length];
      }
      if (outcome.finished) break;
    }
    if (!outcome.finished) throw StateError('$name/$seed no outcome');
    return {
      'map': name,
      'seed': seed,
      'mode': simultaneous ? 'simultaneous' : 'sequential',
      'rounds': snapshot.domain.turn - start,
      'turn': snapshot.domain.turn,
      'condition': outcome.condition.name,
      'winner': outcome.winnerPlayerId,
      'citiesUnits': samples,
      'scores': outcome.scoreByPlayerId,
      'accepted': accepted,
      'skipped': skipped,
      'rejected': rejected,
    };
  }

  void _playRound(int turn) {
    var tick = 0;
    for (final p in players) {
      final end = simultaneous ? SubmitTurnCommand(p.id) : EndTurnCommand(p.id);
      for (final command in [..._plan(p, turn).commands, end]) {
        final commandTick = tick++;
        if (isStaleEconomySimulationCommand(
          command: command,
          state: snapshot.domain,
          actorPlayerId: p.id,
          ruleset: rules,
          mapTiles: map,
        )) {
          skipped++;
          continue;
        }
        final step = const SimulationGameEngineAdapter().apply(
          snapshot: snapshot,
          state: snapshot.domain,
          command: command,
          actorPlayerId: p.id,
          commandTick: commandTick,
          mapView: map,
          ruleset: rules,
          turnPlayerIds: ids,
          requiredTurnSubmissionPlayerIds: ids,
        );
        if (!step.accepted) {
          if (command == end) {
            throw StateError('$name/$seed/$turn ${step.reason}');
          }
          final reason = step.reason ?? 'unknown';
          rejected[reason] = (rejected[reason] ?? 0) + 1;
          continue;
        }
        if (command != end) accepted++;
        snapshot = step.snapshot;
        _recordHostilities(step.events, turn);
      }
    }
  }

  AiTurnPlan _plan(Player p, int turn) {
    final state = snapshot.domain;
    final view = GameView.fromDomainState(
      state,
      forPlayerId: p.id,
      turn: turn,
      mapData: map,
      ruleset: rules,
      engineSnapshot: snapshot,
      recentHostilePlayerIds: [
        for (final h
            in hostiles[p.id]?.entries ?? const <MapEntry<String, int>>[])
          if (turn - h.value <= 4) h.key,
      ],
    );
    final civ = const CivilizationProfileRegistry().profileFor(p.country);
    final hegemony = StabilityInputBuilder.hegemonyContextFor(
      state: state,
      playerId: p.id,
      mapData: map,
    );
    final ai = p.ai!;
    final context = AiContext(
      ruleset: rules,
      mapData: map,
      turn: turn,
      rng: AiRng.fromTurn(turn: turn, playerId: p.id, baseSeed: ai.seed),
      persona: ai.personaForProfile(civ),
      difficulty: ai.difficulty,
      civProfile: civ,
      ownControlPercent: hegemony.controlPercent,
      knownPlayerCount: hegemony.playerCount,
    );
    plans[p.id] = const StrategicPlanner().build(
      view: view,
      context: context,
      previousPlan: plans[p.id],
    );
    // The reference EconomySimulation routes utility to BasicStrategy.
    return const BasicStrategy().plan(
      view,
      context.copyWith(strategicPlan: plans[p.id]),
    );
  }

  // Match the reference EconomySimulation's four-turn hostility memory.
  void _recordHostilities(List<GameEvent> events, int turn) {
    for (final event in events) {
      final hostilities = GameEventDomainDescriptor.forEvent(event).hostilities;
      for (final h in hostilities) {
        (hostiles[h.victimPlayerId] ??= {})[h.hostilePlayerId] = turn;
      }
    }
  }
}
