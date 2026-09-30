import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/combat/application/combat_session_port.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

part 'engine_game_combat_queue_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reload invalidates queued combat despite identical stamps and IDs',
    () async {
      final sessions = [_QueuedEngineSession(), _QueuedEngineSession()];
      var nextSession = 0;
      final gateway = EngineGameSessionGateway(
        assets: _QueueAssetBundle(),
        sessionFactory: () async => sessions[nextSession++],
      );
      addTearDown(gateway.close);
      final original = await gateway.load(_queueAssets);
      final blockedReply = Completer<String>();
      sessions.first.previewReply = blockedReply;
      final first = gateway.combatPreview(
        expectedRevision: original.player.stamp.revision,
        attackerUnitId: 'human-unit',
        defender: (col: 1, row: 0),
      );
      final firstExpectation = expectLater(first, _supersededCombat());
      await pumpEventQueue();
      expect(sessions.first.previewCalls, 1);

      final queuedPreview = gateway.combatPreview(
        expectedRevision: original.player.stamp.revision,
        attackerUnitId: 'human-unit',
        defender: (col: 1, row: 0),
      );
      final previewExpectation = expectLater(
        queuedPreview,
        _supersededCombat(),
      );
      final queuedAttack = gateway.attack(
        expectedRevision: original.player.stamp.revision,
        attack: _queueAttack(original.player.stamp),
      );
      final attackExpectation = expectLater(queuedAttack, _supersededCombat());
      final reload = gateway.load(_queueAssets);
      await pumpEventQueue();
      blockedReply.complete(_combatPreviewResponse());
      await Future.wait([
        firstExpectation,
        previewExpectation,
        attackExpectation,
      ]);
      final replacement = await reload;

      expect(replacement.player.stamp.revision, original.player.stamp.revision);
      expect(
        replacement.player.stamp.stateDigest,
        original.player.stamp.stateDigest,
      );
      expect(replacement.player.stamp.mapHash, original.player.stamp.mapHash);
      expect(
        replacement.player.stamp.rulesetHash,
        original.player.stamp.rulesetHash,
      );
      expect(
        replacement.player.units.map((unit) => unit.id),
        original.player.units.map((unit) => unit.id),
      );
      expect(sessions.first.previewCalls, 1);
      expect(sessions.first.attackCalls, 0);
      expect(sessions.last.previewCalls, 0);
      expect(sessions.last.attackCalls, 0);
    },
  );

  for (final command in [false, true]) {
    test(
      'combat ${command ? 'attack' : 'preview'} rejects stale expected revision before queueing',
      () async {
        final session = _QueuedEngineSession();
        final gateway = EngineGameSessionGateway(
          assets: _QueueAssetBundle(),
          sessionFactory: () async => session,
        );
        addTearDown(gateway.close);
        final scene = await gateway.load(_queueAssets);
        final request = command
            ? gateway.attack(
                expectedRevision: 99,
                attack: _queueAttack(scene.player.stamp),
              )
            : gateway.combatPreview(
                expectedRevision: 99,
                attackerUnitId: 'human-unit',
                defender: (col: 1, row: 0),
              );
        await expectLater(request, _invalidCombat());
        expect(session.previewCalls, 0);
        expect(session.attackCalls, 0);
      },
    );
  }

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('attack requires matching preview $field before queueing', () async {
      final session = _QueuedEngineSession();
      final gateway = EngineGameSessionGateway(
        assets: _QueueAssetBundle(),
        sessionFactory: () async => session,
      );
      addTearDown(gateway.close);
      final scene = await gateway.load(_queueAssets);
      final stamp = scene.player.stamp;
      final changed = SessionStampView(
        revision: field == 'revision' ? stamp.revision + 1 : stamp.revision,
        stateDigest: field == 'stateDigest' ? 'd' * 64 : stamp.stateDigest,
        mapHash: field == 'mapHash' ? 'd' * 64 : stamp.mapHash,
        rulesetHash: field == 'rulesetHash' ? 'd' * 64 : stamp.rulesetHash,
      );
      await expectLater(
        gateway.attack(
          expectedRevision: stamp.revision,
          attack: _queueAttack(changed),
        ),
        _invalidCombat(),
      );
      expect(session.attackCalls, 0);
    });
  }
}

Matcher _supersededCombat() => throwsA(
  isA<CombatSessionException>().having(
    (error) => error.code,
    'code',
    'combat_request_superseded',
  ),
);

Matcher _invalidCombat() => throwsA(
  isA<CombatSessionException>().having(
    (error) => error.code,
    'code',
    'invalid_session_protocol',
  ),
);
