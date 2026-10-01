import 'dart:convert';

import 'package:aonw_server_native/aonw_server_native.dart';
import 'package:test/test.dart';

part 'persisted_state_fingerprint_cases.dart';
part 'server_native_fixture.dart';

void main() {
  _persistedStateFingerprintTests();
  test('packaged native artifact identity fails closed and is exact', () {
    final identity = AonwServerNativeIdentity.read();
    expect(identity.status, AonwServerNativeIdentityStatus.exactMatch);
    expect(identity.apiVersion, aonwServerHostApiVersion);
    expect(identity.buildIdentity, aonwExpectedServerNativeBuildIdentity);
  });

  test('native host exposes player queries and trusted lifecycle commands', () {
    final host = AonwServerNativeHost();
    final world = host.prepareWorld(
      mapDocument: jsonEncode(_mapDocument()),
      rulesetId: 'aonw-standard',
    );
    addTearDown(world.close);
    final created = host.createMatchJson(
      world,
      jsonEncode({
        'apiVersion': aonwServerHostApiVersion,
        'mapHash': world.mapHash,
        'rulesetHash': world.rulesetHash,
        'scenarioDocument': jsonEncode(_scenarioDocument),
        'matchIdentity': _matchIdentity,
        'fogEnabled': true,
      }),
    );
    final initial = _object(created.requireSuccess('matchCreated')['result']);
    final state = _object(initial['state']);
    final behaviorFingerprint = initial['behaviorFingerprint'] as String;
    expect(behaviorFingerprint, isNotEmpty);

    final queried = host.queryPlayerJson(
      world,
      jsonEncode({
        'apiVersion': aonwServerHostApiVersion,
        'behaviorFingerprint': behaviorFingerprint,
        'authenticatedActorPlayerId': 'player-1',
        'activityHistory': null,
        'query': {
          'type': 'reachable',
          'expectedRevision': state['revision'],
          'unitId': 'unit-1',
        },
        'mapHash': world.mapHash,
        'rulesetHash': world.rulesetHash,
        'state': state,
      }),
    );
    final outcome = _object(
      queried.requireSuccess('playerQueryExecuted')['result'],
    );
    final result = _object(outcome['result']);

    expect(outcome['status'], 'success');
    expect(result['type'], 'reachable');
    expect(result['unitId'], 'unit-1');

    _verifyTimeoutPreparation(host, world, state, behaviorFingerprint);

    final applied = host.applySystemCommandJson(
      world,
      jsonEncode({
        'apiVersion': aonwServerHostApiVersion,
        'behaviorFingerprint': behaviorFingerprint,
        'command': {
          'type': 'kickParticipant',
          'expectedRevision': state['revision'],
          'playerId': 'player-2',
          'reason': 'timeout',
          'timeoutStreak': 3,
        },
        'initialEventOffset': 0,
        'activityHistories': <Map<String, Object?>>[],
        'mapHash': world.mapHash,
        'rulesetHash': world.rulesetHash,
        'state': state,
      }),
    );
    final command = _object(applied.requireSuccess('commandApplied')['result']);
    final nextState = _object(command['state']);
    final lifecycle = _object(nextState['turnLifecycle']);

    expect(command['rejection'], isNull);
    expect(command['finalEventOffset'], 1);
    expect(lifecycle['kickedPlayerIds'], ['player-2']);
    expect((command['recipients'] as List<Object?>), hasLength(2));
    _verifyReplay(host, world, created, state, command, nextState);
  });
}

void _verifyTimeoutPreparation(
  AonwServerNativeHost host,
  AonwPreparedServerWorld world,
  Map<String, Object?> state,
  String behaviorFingerprint,
) {
  final prepared = host
      .prepareTurnTimeoutJson(
        world,
        jsonEncode({
          'apiVersion': aonwServerHostApiVersion,
          'behaviorFingerprint': behaviorFingerprint,
          'mapHash': world.mapHash,
          'rulesetHash': world.rulesetHash,
          'state': state,
          'expectedRevision': state['revision'],
          'nextTurnStartedAt': '2026-09-27T12:00:00Z',
        }),
      )
      .requireSuccess('turnTimeoutPrepared');
  expect(prepared['command'], {
    'type': 'finalizeTimedOutTurn',
    'expectedRevision': state['revision'],
    'playerIds': ['player-1', 'player-2'],
    'skippedPlayerIds': ['player-1', 'player-2'],
    'nextTurnStartedAt': '2026-09-27T12:00:00Z',
  });
}

void _verifyReplay(
  AonwServerNativeHost host,
  AonwPreparedServerWorld world,
  AonwServerHostResponse created,
  Map<String, Object?> state,
  Map<String, Object?> command,
  Map<String, Object?> nextState,
) {
  final initial = _object(created.requireSuccess('matchCreated')['result']);
  final projection = _object(initial['projection']);
  final stamp = _object(projection['stamp']);
  final replayRequest = {
    'apiVersion': aonwServerHostApiVersion,
    'mapHash': world.mapHash,
    'rulesetHash': world.rulesetHash,
    'behaviorFingerprint': initial['behaviorFingerprint'],
    'initialState': state,
    'initialStateDigest': stamp['stateDigest'],
    'initialEventOffset': 0,
    'recipientPlayerId': 'player-2',
    'activityHistories': <Map<String, Object?>>[],
    'steps': [
      {
        'record': {
          'kind': 'system',
          'command': {
            'type': 'kickParticipant',
            'expectedRevision': state['revision'],
            'playerId': 'player-2',
            'reason': 'timeout',
            'timeoutStreak': 3,
          },
        },
        'revision': _object(command['stamp'])['revision'],
        'stateDigest': _object(command['stamp'])['stateDigest'],
        'initialEventOffset': 0,
        'finalEventOffset': 1,
      },
    ],
  };
  final replayed = _object(
    host
        .replayBatchJson(world, jsonEncode(replayRequest))
        .requireSuccess('replayBatchExecuted')['result'],
  );
  expect(replayed['state'], nextState);
  expect(replayed['stamp'], command['stamp']);
  expect(replayed['recipientPlayerId'], 'player-2');
  expect(replayed['finalEventOffset'], 1);
  expect(replayed['command'], isNotNull);
  replayRequest['behaviorFingerprint'] = _oldBehaviorFingerprint(
    initial['behaviorFingerprint'] as String,
  );
  expect(
    () => host.replayBatchJson(world, jsonEncode(replayRequest)),
    throwsA(
      isA<AonwServerNativeException>().having(
        (error) => error.code,
        'code',
        'replay_mismatch',
      ),
    ),
  );
}
