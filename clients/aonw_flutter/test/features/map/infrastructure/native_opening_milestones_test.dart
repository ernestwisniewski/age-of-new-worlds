import 'dart:io';

import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/objectives/read_model/active_objectives.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _field = (col: 3, row: 2);
const _settler = 'player-1-settler';

void main() {
  test(
    'Starter goals follow founding, worker production and improvement',
    () async {
      final session = EngineGameSessionGateway(assets: _Assets());
      addTearDown(session.close);
      final scene = await session.startLocalMatch(_starter());
      final game = _Opening(session, scene);
      final start = await game.goals();
      expect(start, contains(ObjectiveTask.chooseResearch));
      expect(start, contains(ObjectiveTask.foundCapital));
      expect(start, isNot(contains(ObjectiveTask.queueWorker)));

      await game.startAgriculture();
      final researching = await game.goals();
      expect(researching, isNot(contains(ObjectiveTask.chooseResearch)));
      expect(researching, contains(ObjectiveTask.foundCapital));
      expect(researching, isNot(contains(ObjectiveTask.queueWorker)));

      await game.foundCapital();
      final capital = await game.goals();
      expect(capital, isNot(contains(ObjectiveTask.chooseResearch)));
      expect(capital, isNot(contains(ObjectiveTask.foundCapital)));
      expect(capital, contains(ObjectiveTask.queueWorker));
      expect(capital, isNot(contains(ObjectiveTask.improveFirstHex)));

      await game.queueWorker();
      final queued = await game.goals();
      expect(game.worker, isNull);
      expect(game.city.ownedDetails!.productionQueue?.target, 'worker');
      expect(queued, isNot(contains(ObjectiveTask.queueWorker)));
      expect(queued, isNot(contains(ObjectiveTask.improveFirstHex)));

      await game.until(() => game.worker != null);
      final trained = await game.goals();
      expect(trained, isNot(contains(ObjectiveTask.queueWorker)));
      expect(trained, contains(ObjectiveTask.improveFirstHex));

      await game.startFarm();
      expect(game.worker!.workerJob, isA<FieldImprovementJobView>());
      expect(game.player.fieldImprovementAt(_field), isNull);
      expect(await game.goals(), contains(ObjectiveTask.improveFirstHex));

      await game.until(() => game.player.fieldImprovementAt(_field) != null);
      expect(
        game.player.fieldImprovementAt(_field)?.improvement,
        FieldImprovementKind.farm,
      );
      final finished = await game.goals();
      expect(finished, isNot(contains(ObjectiveTask.improveFirstHex)));
      expect(game.worker, isNull);
      expect(finished, contains(ObjectiveTask.queueWorker));
    },
  );
}

final class _Opening {
  _Opening(this.session, this.scene) : player = scene.player;

  final EngineGameSessionGateway session;
  final MapScene scene;
  PlayerMapView player;

  int get revision => player.stamp.revision;
  VisibleUnitView? get worker => player.units
      .where(
        (u) =>
            u.ownerPlayerId == player.actorPlayerId &&
            u.kind == VisibleUnitKind.worker,
      )
      .singleOrNull;
  CityView get city =>
      player.cities.singleWhere((c) => c.ownerPlayerId == player.actorPlayerId);

  Future<List<ObjectiveTask>> goals() async {
    final research = await session.capabilities.research.researchOptions(
      expectedRevision: revision,
    );
    final goals = activeObjectives(
      player: player,
      sites: scene.map.objectives,
      mapTileCount: scene.map.tiles.length,
      research: research,
    );
    return goals.map((g) => g.task).toList();
  }

  Future<void> startAgriculture() async {
    final research = await session.capabilities.research.selectTechnology(
      expectedRevision: revision,
      technology: TechnologyIdView.agriculture,
    );
    expect(research.accepted, isTrue, reason: research.rejectionCode?.name);
    player = research.player!;
  }

  Future<void> foundCapital() async {
    final cities = session.capabilities.cities;
    final options = await cities.cityFoundingOptions(
      expectedRevision: revision,
      founderUnitId: _settler,
      // Claim the hills next to the settler and the wheat beyond them.
      selectedControlledHexes: const [(col: 3, row: 1)],
      toggle: _field,
    );
    expect(options.canConfirm, isTrue);
    final founded = await cities.executeCityAction(
      expectedRevision: revision,
      action: FoundCityActionView(
        founderUnitId: _settler,
        controlledHexes: options.selectedControlledHexes,
      ),
    );
    expect(founded.accepted, isTrue, reason: founded.rejectionCode?.name);
    player = founded.player!;
    await until(
      () => player.cities.any((c) => c.ownerPlayerId == player.actorPlayerId),
    );
  }

  Future<void> queueWorker() async {
    final queued = await session.capabilities.production
        .executeProductionAction(
          expectedRevision: revision,
          action: StartUnitProductionActionView(
            cityId: city.id,
            unit: VisibleUnitKind.worker,
            resourceOptionIndex: null,
          ),
        );
    expect(queued.accepted, isTrue, reason: queued.rejectionCode?.name);
    player = queued.player!;
  }

  Future<void> startFarm() async {
    final id = worker!.id;
    final move = await session.capabilities.movement.moveUnit(
      expectedRevision: revision,
      unitId: id,
      target: _field,
    );
    expect(move.accepted, isTrue, reason: move.rejectionCode?.name);
    player = move.player!;
    await until(
      () =>
          worker!.coordinate == _field &&
          worker!.movementUnits > 0 &&
          player.research.activeTechnologyId == null,
    );
    final workers = session.capabilities.workers;
    final options = await workers.workerOptions(
      expectedRevision: revision,
      unitId: id,
    );
    final farm = options.improvements.singleWhere(
      (i) => i.improvement == FieldImprovementKind.farm,
    );
    final job = await workers.executeWorkerAction(
      expectedRevision: revision,
      action: ConfirmWorkerImprovementActionView(
        unitId: id,
        improvement: farm.improvement,
      ),
    );
    expect(job.accepted, isTrue, reason: job.rejectionCode?.name);
    player = job.player!;
  }

  // Use two human seats so the opponent cannot interrupt the opening.
  // Wait for the engine to finish each order at its own pace.
  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 30 && !done(); i++) {
      for (final next in ['player-2', 'player-1']) {
        final end = await session.capabilities.turns.endTurn(
          expectedRevision: revision,
        );
        expect(end.accepted, isTrue, reason: end.rejectionCode?.name);
        player = await session.handoffLocalActor(next);
      }
    }
    expect(done(), isTrue, reason: 'milestone missing on turn ${player.turn}');
  }
}

LocalMatchSetupView _starter() => LocalMatchSetupView(
  assets: LocalGameCatalog.entries
      .singleWhere((entry) => entry.id == LocalGameScenarioView.starterDuel)
      .assets,
  fogEnabled: true,
  participants: [
    LocalParticipantSetupView(
      id: 'player-1',
      name: 'Player',
      colorValue: 0xff3d5a80,
      country: LocalPlayerCountryView.poland,
      control: LocalPlayerControlView.human,
    ),
    LocalParticipantSetupView(
      id: 'player-2',
      name: 'Rival',
      colorValue: 0xffee6c4d,
      country: LocalPlayerCountryView.japan,
      control: LocalPlayerControlView.human,
    ),
  ],
);

final class _Assets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}
