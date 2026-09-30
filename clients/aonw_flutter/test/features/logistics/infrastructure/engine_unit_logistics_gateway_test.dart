import 'dart:async';
import 'dart:convert';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/infrastructure/engine_unit_logistics_gateway.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_context.dart';
import 'package:aonw_flutter/features/map/infrastructure/recipient_projection_cache.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

part 'engine_unit_logistics_gateway_fixture.dart';

const _detach = DetachTroopActionView(
  unitId: 'preview-commander',
  troopKind: LogisticsTroopKindView.warrior,
);

void main() {
  const gateway = EngineUnitLogisticsGateway();
  late EngineGameSessionContext context;
  setUp(() => context = _context());

  test(
    'sends exact query identity and maps native detachment options',
    () async {
      final result = await gateway.options(
        readContext: () => context,
        expectedRevision: 0,
        unitId: 'preview-commander',
        send: (captured, request) async {
          expect(captured, context);
          expect(jsonDecode(request.toPlayerQueryJson()), {
            'type': 'unitLogisticsOptions',
            'expectedRevision': 0,
            'unitId': 'preview-commander',
          });
          return _optionsResponse();
        },
      );
      expect(result.detachments.single.destination, (col: 0, row: 1));
    },
  );

  for (final field in ['revision', 'actor', 'unit']) {
    for (final command in [false, true]) {
      test(
        'logistics rejects stale initial $field before transport ($command)',
        () async {
          context = _changeContext(context, field);
          var sends = 0;
          final request = command
              ? gateway.execute(
                  readContext: () => context,
                  expectedRevision: 0,
                  action: _detach,
                  send: (_, _) async {
                    sends++;
                    return _commandResponse();
                  },
                  applyPatch: (_, _) async => _acceptedPlayer(),
                )
              : gateway.options(
                  readContext: () => context,
                  expectedRevision: 0,
                  unitId: 'preview-commander',
                  send: (_, _) async {
                    sends++;
                    return _optionsResponse();
                  },
                );
          await expectLater(request, _failure('invalid_session_protocol'));
          expect(sends, 0);
        },
      );
    }
  }

  for (final field in [
    'session',
    'generation',
    'actor',
    'actor-return',
    'revision',
    'stateDigest',
    'mapHash',
    'rulesetHash',
    'unit',
  ]) {
    for (final command in [false, true]) {
      test(
        'delayed logistics $field is discarded before mapping or patch ($command)',
        () async {
          final original = context;
          final reply = Completer<AonwClientResponse>();
          var patches = 0;
          final request = command
              ? gateway.execute(
                  readContext: () => context,
                  expectedRevision: 0,
                  action: _detach,
                  send: (_, _) => reply.future,
                  applyPatch: (_, _) async {
                    patches++;
                    return _acceptedPlayer();
                  },
                )
              : gateway.options(
                  readContext: () => context,
                  expectedRevision: 0,
                  unitId: 'preview-commander',
                  send: (_, _) => reply.future,
                );
          final expectation = expectLater(
            request,
            _failure(
              field == 'unit'
                  ? 'invalid_session_protocol'
                  : 'unit_logistics_request_superseded',
            ),
          );
          context = _changeContext(original, field);
          if (field == 'actor-return') {
            context = (
              session: original.session,
              generation: 3,
              actorPlayerId: original.actorPlayerId,
              player: original.player,
              map: original.map,
              cache: original.cache,
            );
          }
          reply.complete(command ? _commandResponse() : _optionsResponse());
          await expectation;
          expect(patches, 0);
        },
      );
    }
  }

  test(
    'accepted native patch may replace context stamp without superseding itself',
    () async {
      final original = context;
      final result = await gateway.execute(
        readContext: () => context,
        expectedRevision: 0,
        action: _detach,
        send: (_, request) async {
          expect(jsonDecode(request.toPlayerCommandJson()), {
            'type': 'detachTroop',
            'expectedRevision': 0,
            'unitId': 'preview-commander',
            'troopKind': 'warrior',
          });
          return _commandResponse();
        },
        applyPatch: (captured, command) async {
          expect(captured, original);
          expect(command.stamp.stateDigest, 'd' * 64);
          final player = _acceptedPlayer();
          context = (
            session: original.session,
            generation: original.generation,
            actorPlayerId: original.actorPlayerId,
            player: player,
            map: original.map,
            cache: original.cache,
          );
          return player;
        },
      );
      expect(result.accepted, isTrue);
      expect(result.player, same(context.player));
      final execution = result.execution! as TroopDetachmentExecutionView;
      expect(execution.detachedUnitId, 'detached-warrior');
      expect(execution.destination, (col: 0, row: 1));
    },
  );

  for (final field in [
    'actor',
    'revision',
    'stateDigest',
    'mapHash',
    'rulesetHash',
  ]) {
    test(
      'applied logistics recipient requires exact evidence $field',
      () async {
        await expectLater(
          gateway.execute(
            readContext: () => context,
            expectedRevision: 0,
            action: _detach,
            send: (_, _) async => _commandResponse(),
            applyPatch: (_, _) async => _acceptedPlayer(field: field),
          ),
          _failure('invalid_session_protocol'),
        );
      },
    );
  }
}

Matcher _failure(String code) => throwsA(
  isA<UnitLogisticsSessionException>().having(
    (error) => error.code,
    'code',
    code,
  ),
);
