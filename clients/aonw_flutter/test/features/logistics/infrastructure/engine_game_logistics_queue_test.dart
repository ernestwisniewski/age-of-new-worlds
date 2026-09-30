import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

part 'engine_game_logistics_queue_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reload invalidates queued logistics despite identical stamps and IDs',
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
      sessions.first.queryReply = blockedReply;
      final first = gateway.unitLogisticsOptions(
        expectedRevision: original.player.stamp.revision,
        unitId: 'human-unit',
      );
      final firstExpectation = expectLater(first, _supersededLogistics());
      await pumpEventQueue();
      expect(sessions.first.queryCalls, 1);

      final queuedOptions = gateway.unitLogisticsOptions(
        expectedRevision: original.player.stamp.revision,
        unitId: 'human-unit',
      );
      final optionsExpectation = expectLater(
        queuedOptions,
        _supersededLogistics(),
      );
      final queuedDetach = gateway.executeUnitLogistics(
        expectedRevision: original.player.stamp.revision,
        action: const DetachTroopActionView(
          unitId: 'human-unit',
          troopKind: LogisticsTroopKindView.warrior,
        ),
      );
      final detachExpectation = expectLater(
        queuedDetach,
        _supersededLogistics(),
      );
      final reload = gateway.load(_queueAssets);
      await pumpEventQueue();
      blockedReply.complete(_logisticsOptionsResponse());
      await Future.wait([
        firstExpectation,
        optionsExpectation,
        detachExpectation,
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
      expect(sessions.first.queryCalls, 1);
      expect(sessions.first.commandCalls, 0);
      expect(sessions.last.queryCalls, 0);
      expect(sessions.last.commandCalls, 0);
    },
  );

  for (final command in [false, true]) {
    test(
      'logistics ${command ? 'detach' : 'options'} rejects stale expected revision before queueing',
      () async {
        final session = _QueuedEngineSession();
        final gateway = EngineGameSessionGateway(
          assets: _QueueAssetBundle(),
          sessionFactory: () async => session,
        );
        addTearDown(gateway.close);
        await gateway.load(_queueAssets);
        final request = command
            ? gateway.executeUnitLogistics(
                expectedRevision: 99,
                action: const DetachTroopActionView(
                  unitId: 'human-unit',
                  troopKind: LogisticsTroopKindView.warrior,
                ),
              )
            : gateway.unitLogisticsOptions(
                expectedRevision: 99,
                unitId: 'human-unit',
              );
        await expectLater(request, _invalidLogistics());
        expect(session.queryCalls, 0);
        expect(session.commandCalls, 0);
      },
    );
  }
}

Matcher _supersededLogistics() => throwsA(
  isA<UnitLogisticsSessionException>().having(
    (error) => error.code,
    'code',
    'unit_logistics_request_superseded',
  ),
);

Matcher _invalidLogistics() => throwsA(
  isA<UnitLogisticsSessionException>().having(
    (error) => error.code,
    'code',
    'invalid_session_protocol',
  ),
);
