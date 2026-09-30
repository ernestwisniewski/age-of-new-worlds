import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'native attack picker cancels locally and confirms exactly one command',
    () async {
      final native = await createAonwEngineSession();
      expect(native, isNotNull);
      final transport = _CountingSession(native!);
      final gateway = EngineGameSessionGateway(
        assets: _CombatAssets(),
        sessionFactory: () async => transport,
      );
      final controller = MapCoordinator(
        capabilities: gateway.capabilities,
        assets: _assets,
      );
      addTearDown(controller.dispose);
      await controller.load();
      controller.select((col: 1, row: 1));
      await _waitFor(controller, _selectionSettled);
      expect(controller.canStartAttackTargeting, isTrue);
      final before = _ready(controller).recipient.stamp;
      final options = _ready(
        controller,
      ).interaction.actionDeck!.options!.attack;
      expect(options.targets.map((t) => t.target.id), contains('defender'));
      controller.startAttackTargeting();
      controller.select((col: 2, row: 1));
      await _waitFor(
        controller,
        (state) => state.interaction.combat?.loading == false,
      );
      expect(controller.canConfirmCombat, isTrue);
      expect(
        _ready(controller).interaction.combat?.preview?.target.id,
        'defender',
      );
      controller.cancelInteraction();
      await _waitFor(controller, _selectionSettled);
      expect(_ready(controller).interaction.attackTargeting, isNull);
      expect(
        _ready(controller).recipient.stamp.stateDigest,
        before.stateDigest,
      );
      expect(transport.attacks, 0);
      expect(transport.movementCommands, 0);
      controller.startAttackTargeting();
      controller.select((col: 2, row: 1));
      await _waitFor(
        controller,
        (state) => state.interaction.combat?.loading == false,
      );
      controller.confirmCombat();
      controller.confirmCombat();
      await _waitFor(
        controller,
        (state) => !(state.interaction.combat?.commandPending ?? false),
      );
      final after = _ready(controller);
      expect(transport.previews, 2);
      expect(transport.attacks, 1);
      expect(transport.movementCommands, 0);
      expect(after.recipient.stamp.revision, before.revision + 1);
      expect(after.interaction.combat?.lastExecution, isNotNull);
      expect(after.interaction.attackTargeting, isNull);
      expect(controller.canConfirmCombat, isFalse);
      expect(
        after.interaction.combat?.lastExecution?.preview.target.id,
        'defender',
      );
      expect(after.interaction.combat?.failure, isNull);
    },
  );
}

GameSessionReady _ready(MapCoordinator controller) =>
    controller.state as GameSessionReady;

bool _selectionSettled(GameSessionReady state) =>
    !state.interaction.movementPending &&
    state.interaction.actionDeck?.loading == false;

Future<void> _waitFor(
  MapCoordinator controller,
  bool Function(GameSessionReady) condition,
) async {
  if (controller.state case final GameSessionReady ready
      when condition(ready)) {
    return;
  }
  await controller.changes
      .where((state) => state is GameSessionReady)
      .cast<GameSessionReady>()
      .firstWhere(condition)
      .timeout(const Duration(seconds: 10));
  // User input follows the current synchronous state notification.
  await Future<void>.delayed(Duration.zero);
}

final class _CountingSession implements AonwEngineSession {
  _CountingSession(this.native);
  final AonwEngineSession native;
  var attacks = 0;
  var previews = 0;
  var movementCommands = 0;

  @override
  Future<String> requestJson(String document) {
    final request =
        (jsonDecode(document) as Map<String, dynamic>)['request']
            as Map<String, dynamic>;
    final operation = request[request['type'] == 'query' ? 'query' : 'command'];
    switch (operation is Map<String, dynamic> ? operation['type'] : null) {
      case 'attackHex':
        attacks++;
      case 'combatPreview':
        previews++;
      case 'moveUnit':
        movementCommands++;
    }
    return native.requestJson(document);
  }

  @override
  Future<void> close() => native.close();
}

final class _CombatAssets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = key == 'attack-smoke-scenario.json'
        ? utf8.encode(_scenario)
        : await File(key).readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

const _assets = MapAssetPaths(
  document: 'assets/maps/aonw2_starter/map.json',
  bundleManifest: 'assets/maps/aonw2_starter/map_texture_manifest.json',
  scenarioDocument: 'attack-smoke-scenario.json',
  actorPlayerId: 'player-1',
);

final _scenario = jsonEncode(const {
  'schemaVersion': 1,
  'scenarioId': 'native-attack-targeting',
  'mapId': 'aonw2_starter',
  'rulesetId': 'aonw-standard',
  'initialUnits': [
    {
      'id': 'attacker',
      'ownerPlayerId': 'player-1',
      'kind': 'warrior',
      'name': 'Attacker',
      'col': 1,
      'row': 1,
    },
    {
      'id': 'defender',
      'ownerPlayerId': 'player-2',
      'kind': 'settler',
      'name': 'Defender',
      'col': 2,
      'row': 1,
    },
  ],
});
