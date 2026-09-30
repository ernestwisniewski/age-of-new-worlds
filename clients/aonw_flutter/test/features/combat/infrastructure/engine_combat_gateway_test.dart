import 'dart:async';
import 'dart:convert';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/combat/application/combat_session_port.dart';
import 'package:aonw_flutter/features/combat/infrastructure/engine_combat_gateway.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_context.dart';
import 'package:aonw_flutter/features/map/infrastructure/recipient_projection_cache.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

part 'engine_combat_gateway_fixture.dart';

void main() {
  const gateway = EngineCombatGateway();
  late EngineGameSessionContext context;

  setUp(() => context = _context());

  test(
    'sends the exact revision and identities from the captured context',
    () async {
      final result = await gateway.preview(
        readContext: () => context,
        expectedRevision: 0,
        attackerUnitId: 'preview-commander',
        defender: (col: 1, row: 0),
        send: (captured, request) async {
          expect(captured, context);
          expect(jsonDecode(request.toPlayerQueryJson()), {
            'type': 'combatPreview',
            'expectedRevision': 0,
            'attackerUnitId': 'preview-commander',
            'defender': {'col': 1, 'row': 0},
          });
          return _response();
        },
      );
      expect(result.target.id, 'enemy');
    },
  );

  test('does not send when the caller revision is already stale', () async {
    var sends = 0;
    await expectLater(
      gateway.preview(
        readContext: () => context,
        expectedRevision: 1,
        attackerUnitId: 'preview-commander',
        defender: (col: 1, row: 0),
        send: (_, _) async {
          sends += 1;
          return _response();
        },
      ),
      throwsA(
        isA<CombatSessionException>().having(
          (error) => error.code,
          'code',
          'invalid_session_protocol',
        ),
      ),
    );
    expect(sends, 0);
  });

  for (final field in ['session', 'generation', 'actor']) {
    test('rejects a delayed preview after changing $field', () async {
      final original = context;
      final reply = Completer<AonwClientResponse>();
      final request = gateway.preview(
        readContext: () => context,
        expectedRevision: 0,
        attackerUnitId: 'preview-commander',
        defender: (col: 1, row: 0),
        send: (_, _) => reply.future,
      );
      final expectation = expectLater(
        request,
        throwsA(
          isA<CombatSessionException>().having(
            (error) => error.code,
            'code',
            'combat_preview_superseded',
          ),
        ),
      );
      context = (
        session: field == 'session' ? _NoopEngineSession() : original.session,
        generation: field == 'generation' ? 2 : original.generation,
        actorPlayerId: field == 'actor'
            ? 'another-player'
            : original.actorPlayerId,
        player: original.player,
        map: original.map,
        cache: original.cache,
      );
      reply.complete(_response());
      await expectation;
    });
  }

  for (final field in [
    'revision',
    'stateDigest',
    'mapHash',
    'rulesetHash',
    'target',
  ]) {
    test('rejects a delayed preview after changing recipient $field', () async {
      final original = context;
      final reply = Completer<AonwClientResponse>();
      final request = gateway.preview(
        readContext: () => context,
        expectedRevision: 0,
        attackerUnitId: 'preview-commander',
        defender: (col: 1, row: 0),
        send: (_, _) => reply.future,
      );
      final expectation = expectLater(
        request,
        throwsA(
          isA<CombatSessionException>().having(
            (error) => error.code,
            'code',
            'invalid_session_protocol',
          ),
        ),
      );
      final previous = original.player;
      final player = PlayerMapView.preview(
        actorPlayerId: previous.actorPlayerId,
        stamp: SessionStampView(
          revision: field == 'revision' ? 1 : previous.stamp.revision,
          stateDigest: field == 'stateDigest'
              ? 'd' * 64
              : previous.stamp.stateDigest,
          mapHash: field == 'mapHash' ? 'd' * 64 : previous.stamp.mapHash,
          rulesetHash: field == 'rulesetHash'
              ? 'd' * 64
              : previous.stamp.rulesetHash,
        ),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit(), if (field != 'target') previous.units[1]],
      );
      context = (
        session: original.session,
        generation: original.generation,
        actorPlayerId: original.actorPlayerId,
        player: player,
        map: original.map,
        cache: original.cache,
      );
      reply.complete(_response());
      await expectation;
    });
  }
}
