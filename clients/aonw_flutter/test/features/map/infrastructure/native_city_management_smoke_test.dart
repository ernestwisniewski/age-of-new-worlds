import 'dart:async';
import 'dart:io';

import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/application/city_workflow.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_details_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../integration_test/support/native_replay_fixture.dart';

void main() {
  test(
    'native city compares two buildings then reports pin and unpin against refreshed income',
    () async {
      final gateway = EngineGameSessionGateway(assets: _Assets());
      addTearDown(gateway.close);
      final scene = await _firstCity(gateway);
      final city = scene.player.cities.firstWhere(
        (value) => value.ownedDetails != null,
      );
      final stamp = scene.player.stamp;
      final production = gateway.capabilities.production;
      final catalog = await production.productionOverview(
        expectedRevision: stamp.revision,
        cityId: city.id,
      );
      final choices = catalog.options.buildings
          .where((option) => !option.availability.completedInCity)
          .take(2);
      expect(choices, hasLength(2));
      for (final option in choices) {
        final details = await production.productionDetails(
          expectedRevision: stamp.revision,
          cityId: city.id,
          target: option.target,
        );
        expect(details.effects, isA<BuildingProductionDetailsView>());
        expect(details.stamp.matches(stamp), isTrue);
      }
      final session = gateway.capabilities.cities;
      final before = await session.inspectCity(
        expectedRevision: stamp.revision,
        cityId: city.id,
      );
      expect(before.tileContributions, isNotEmpty);
      final target = before.workedHexes.availableHexes.last;
      var ready = GameSessionReady.initial(scene).withInteraction(
        MapInteractionState(
          selected: city.center,
          city: CityState(
            cityId: city.id,
            managementMode: CityManagementMode.workedHexes,
            inspection: before,
          ),
        ),
      );
      final workflow = CityWorkflow(
        session: session,
        diagnosticReporter: (code, error, _) => fail('$code $error'),
      );
      for (final pinned in [true, false]) {
        final current = ready.interaction.city!.inspection!.economy;
        ready = await _toggle(workflow, ready, city.id, target);
        final result = ready.interaction.city!;
        expect(result.failure, isNull);
        final after = result.inspection!;
        expect(after.workedHexes.selectedHexes.contains(target), pinned);
        expect(result.workedChange!.pinned, pinned);
        expect(
          result.workedChange!.food,
          after.economy.netYield.food - current.netYield.food,
        );
        expect(
          result.workedChange!.production,
          after.economy.netYield.production - current.netYield.production,
        );
        expect(
          result.workedChange!.gold,
          after.economy.netYield.gold - current.netYield.gold,
        );
        expect(
          result.workedChange!.defense,
          after.economy.netYield.defense - current.netYield.defense,
        );
        expect(
          result.workedChange!.science,
          after.economy.science.total - current.science.total,
        );
      }
      expect(ready.recipient.stamp.revision, stamp.revision + 2);
    },
  );
}

Future<GameSessionReady> _toggle(
  CityWorkflow workflow,
  GameSessionReady initial,
  String cityId,
  MapHexCoordinate target,
) {
  var state = initial;
  final refreshed = Completer<GameSessionReady>();
  workflow.execute(
    action: ToggleWorkedHexActionView(cityId: cityId, target: target),
    readState: () => state,
    isDisposed: () => false,
    publish: (next) {
      state = next;
      final city = state.interaction.city!;
      if (!city.commandPending && !city.loading) refreshed.complete(state);
    },
  );
  expect(state.interaction.city!.commandPending, isTrue);
  return refreshed.future;
}

Future<MapScene> _firstCity(EngineGameSessionGateway gateway) async {
  final scene = await gateway.startLocalMatch(nativeReplaySetup());
  final session = gateway.capabilities.cities;
  final options = await session.cityFoundingOptions(
    expectedRevision: scene.player.stamp.revision,
    founderUnitId: 'player-1-settler',
  );
  final order = await session.executeCityAction(
    expectedRevision: scene.player.stamp.revision,
    action: FoundCityActionView(
      founderUnitId: options.founderUnitId,
      controlledHexes: options.availableControlledHexes
          .take(options.requiredControlledHexes)
          .toList(),
    ),
  );
  expect(order.accepted, isTrue, reason: order.rejectionCode?.name);
  var player = order.player!;
  for (var turn = 0; turn < 6; turn++) {
    if (player.cities.any((item) => item.ownedDetails != null)) {
      return scene.withPlayer(player);
    }
    final end = await gateway.capabilities.turns.endTurn(
      expectedRevision: player.stamp.revision,
    );
    expect(end.accepted, isTrue);
    final ai = await gateway.advanceAiTurn(
      LocalAiTurnRequestView(aiPlayerId: 'player-2', humanPlayerId: 'player-1'),
    );
    player = ai.player;
  }
  fail('No city was founded in the opening turns.');
}

final class _Assets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}
