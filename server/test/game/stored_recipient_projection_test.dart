import 'dart:convert';

import 'package:aonw_server/src/game/service/stored_recipient_projection.dart';
import 'package:test/test.dart';

typedef _Json = Map<String, Object?>;

void main() {
  test('live resync uses Rust only at the identical stored stamp', () {
    final historical = _snapshot();
    historical['pendingAction'] = {'type': 'researchSelection'};
    historical['turnLifecycle'] = _lifecycle(canEndTurn: false);
    final old = jsonEncode(historical);
    final current = _decode(_fallback(old));
    // The historical offer was disabled by a pending workflow. The new
    // eligibility fact must come from the matching canonical projection.
    current['turnLifecycle'] = _lifecycle(canEndTurn: true);
    expect(
      storedSnapshotForClient(old, projectRecipient: () => historical),
      _fallback(old),
    );
    final research = current['research'] as _Json;
    research['completedTechnologies'] = [
      {'technologyId': 'agriculture', 'catalogColumn': 0},
    ];
    expect(
      storedSnapshotForClient(old, projectRecipient: () => current),
      jsonEncode(current),
    );
    for (final key in _stamp.keys) {
      final wrong = {
        ...current,
        'stamp': {..._stamp, key: key == 'revision' ? 8 : 'other'},
      };
      expect(
        storedSnapshotForClient(old, projectRecipient: () => wrong),
        _fallback(old),
      );
    }
    final fresh = '  ${jsonEncode(current)} ';
    expect(
      storedSnapshotForClient(
        fresh,
        projectRecipient: () => fail('reprojection'),
      ),
      fresh,
    );
  });

  test(
    'fallback omits unseen construction and never guesses available unlocks',
    () {
      final result = _decode(_fallback(jsonEncode(_snapshot())));
      final research = result['research'] as _Json;
      expect(research, isNot(contains('cityArchitecture')));
      expect(research['dominantEra'], 'strategy');
      expect(research['completedTechnologies'], isEmpty);
      _expectVisible(result['fieldImprovements'], result['roads']);
      final victory = result['victory'] as _Json;
      expect(victory, isNot(contains('status')));
      expect(victory, isNot(contains('guidance')));
      final noFog = _snapshot();
      (noFog['fog'] as _Json)['enabled'] = false;
      final all = _decode(_fallback(jsonEncode(noFog)));
      expect(all['fieldImprovements'], hasLength(2));
      expect(all['roads'], hasLength(2));
    },
  );

  test('old victory counters preserve decimal boundaries and zero terrain', () {
    for (final (percent, held, total, missing, reached) in [
      (60, 0, 0, 0, 0),
      (60, 2, 4, 1, 83),
      (60, 3, 4, 0, 100),
      (60, 54, 100, 6, 90),
      (60.01, 60, 100, 1, 99),
      (58.2, 291, 500, 0, 100),
      (100, 0xfffffffe, 0xffffffff, 1, 99),
    ]) {
      final old = _snapshot();
      old['victory'] = _victory(percent, held, total);
      final result = _decode(_fallback(jsonEncode(old)));
      final victory = result['victory'] as _Json;
      final entry = (victory['domination'] as List<Object?>).single as _Json;
      expect(entry['missingControlHexes'], missing);
      expect(entry['targetProgressPercent'], reached);
    }
  });

  test('duplicate transforms historical snapshot and patch without replay', () {
    final old = _outcome();
    final ledger = jsonEncode(old);
    final converted = storedOutcomeForClient(ledger, 'p1');
    expect(storedOutcomeForClient(ledger, 'p1'), converted);
    expect(storedOutcomeForClient(' $converted ', 'p1'), ' $converted ');
    final result = _decode(converted);
    expect(result['stamp'], _stamp);
    expect(result['rejection'], old['rejection']);
    final recipient = result['recipient'] as _Json;
    final original = old['recipient'] as _Json;
    expect(recipient['recipientPlayerId'], 'p1');
    expect(recipient['events'], original['events']);
    expect(recipient['evidence'], original['evidence']);
    final snapshot = recipient['snapshot'] as _Json;
    final patch = recipient['patch'] as _Json;
    expect(patch['fromRevision'], 6);
    expect(patch['toRevision'], 7);
    expect(patch['research'], snapshot['research']);
    expect(patch['economy'], snapshot['economy']);
    final forecast = (snapshot['economy'] as _Json)['forecast'] as _Json;
    expect(forecast, isNot(contains('treasuryWarning')));
    expect(forecast['treasury'], 1);
    expect(patch['victory'], snapshot['victory']);
    _expectVisible(patch['upsertedFieldImprovements'], patch['upsertedRoads']);
    expect(patch['removedRoadCoordinates'], isEmpty);
    expect(patch['removedFieldImprovementCoordinates'], isEmpty);
    expect(ledger, jsonEncode(old));
  });

  test('nullable patch fields stay absent on a rejected retry', () {
    final old = _outcome()..['rejection'] = 'stale_revision';
    final patch = ((old['recipient'] as _Json)['patch'] as _Json);
    patch['research'] = null;
    patch['victory'] = null;
    final result = _decode(storedOutcomeForClient(jsonEncode(old), 'p1'));
    final updated = ((result['recipient'] as _Json)['patch'] as _Json);
    expect(result['rejection'], 'stale_revision');
    expect(updated['research'], isNull);
    expect(updated['victory'], isNull);
  });

  test('mixed and malformed historical documents fail closed', () {
    for (final corrupt in <void Function(_Json)>[
      (s) => s.remove('fog'),
      (s) => ((s['economy'] as _Json)['forecast'] as _Json).remove(
        'treasuryWarning',
      ),
      (s) => (s['research'] as _Json)['completedTechnologies'] = [],
      (s) => (s['research'] as _Json)['cityArchitecture'] = 'invented',
      (s) => (s['victory'] as _Json).remove('guidance'),
      (s) => (s['victory'] as _Json)['status'] = {},
      (s) => s['victory'] = _victory(0, 1, 3),
      (s) => s['victory'] = _victory(60, 4, 3),
      (s) =>
          ((s['fieldImprovements'] as List<Object?>).last
                  as _Json)['ownedByRecipient'] =
              true,
    ]) {
      final snapshot = _snapshot();
      corrupt(snapshot);
      expect(() => _fallback(jsonEncode(snapshot)), throwsFormatException);
    }
    final original = _outcome();
    expect(
      () => storedOutcomeForClient(jsonEncode(original), 'p2'),
      throwsFormatException,
    );
    final recipient = original['recipient'] as _Json;
    final patch = recipient['patch'] as _Json;
    patch['toRevision'] = 8;
    expect(
      () => storedOutcomeForClient(jsonEncode(original), 'p1'),
      throwsFormatException,
    );
    patch['toRevision'] = 7;
    (patch['research'] as _Json)['completedTechnologies'] = [];
    expect(
      () => storedOutcomeForClient(jsonEncode(original), 'p1'),
      throwsFormatException,
    );
  });
}

String _fallback(String text) =>
    storedSnapshotForClient(text, projectRecipient: () => null);

_Json _decode(String text) => jsonDecode(text) as _Json;

void _expectVisible(Object? improvements, Object? roads) {
  expect(improvements, [
    {'coordinate': _visible, 'improvement': 'farm', 'ownedByRecipient': false},
  ]);
  expect(roads, [
    {'coordinate': _visible, 'condition': 'operational'},
  ]);
}

const _visible = {'col': 1, 'row': 1};
const _unseen = {'col': 2, 'row': 1};
const _stamp = {
  'revision': 7,
  'stateDigest': 'old',
  'mapHash': 'm',
  'rulesetHash': 'r',
};

_Json _lifecycle({required bool canEndTurn}) => {
  'ownState': 'active',
  'ownSubmitted': false,
  'requiredSubmissionCount': 2,
  'submittedCount': 0,
  'canEndTurn': canEndTurn,
};

_Json _snapshot() => {
  'stamp': _stamp,
  'turn': 3,
  'turnMode': 'simultaneous',
  'participants': [],
  'fog': {
    'enabled': true,
    'visibleHexes': [_visible],
    'discoveredHexes': [_visible, _unseen],
  },
  'economy': {
    'forecast': <String, Object?>{
      'treasury': 1,
      'treasuryWarning': 'deficitWithinThreeTurns',
      'cityIncome': 1,
      'projectIncome': 0,
      'grossIncome': 1,
      'netPerTurn': -1,
      'citySources': [],
      'projectSources': [],
      'upkeep': {},
      'stability': {},
    },
  },
  'outcome': {},
  'turnLifecycle': _lifecycle(canEndTurn: true),
  'research': {
    'dominantEra': 'strategy',
    'cityArchitecture': 'industryModern',
    'activeTechnologyId': null,
    'activeProgress': null,
    'activeEffectiveCost': null,
    'scienceOverflow': 0,
    'scienceYield': <String, Object?>{},
  },
  'victory': _victory(60, 2, 4),
  'pendingAction': null,
  'cityFoundingDraft': null,
  'diplomacy': {},
  'units': [],
  'cities': [],
  'artifacts': [],
  'fieldImprovements': [
    for (final tile in [_visible, _unseen])
      {'coordinate': tile, 'improvement': 'farm', 'eraColumn': 3},
  ],
  'roads': [
    for (final tile in [_visible, _unseen])
      {'coordinate': tile, 'condition': 'operational'},
  ],
};

_Json _victory(num percent, int controlled, int total) => {
  'status': {'kind': 'domination', 'critical': false, 'leaderPlayerId': 'p1'},
  'guidance': {'goal': 'none', 'remaining': 0, 'threat': null},
  'conquestEnabled': true,
  'dominationEnabled': true,
  'dominationRequiredControlPercent': percent,
  'dominationRequiredHoldTurns': 5,
  'culturalEnabled': false,
  'culturalRequiredArtifacts': 6,
  'culturalRequiredHoldTurns': 5,
  'scoreFallbackEnabled': false,
  'turnLimit': null,
  'remainingTurns': null,
  'scoreByPlayerId': {'p1': 0},
  'domination': [
    {
      'playerId': 'p1',
      'controlledPassableHexes': controlled,
      'totalPassableHexes': total,
      'holdTurns': 0,
    },
  ],
  'ownCultural': {'uniqueStoredArtifacts': 0, 'holdTurns': 0},
  'mapObjectives': [],
};

_Json _outcome() {
  final view = _snapshot();
  return {
    'stamp': _stamp,
    'rejection': null,
    'recipient': {
      'recipientPlayerId': 'p1',
      'snapshot': view,
      'events': [
        {'kind': 'example'},
      ],
      'evidence': {'original': true},
      'patch': {
        'fromRevision': 6,
        'toRevision': 7,
        'turn': 3,
        'turnMode': 'simultaneous',
        'fog': null,
        'economy': view['economy'],
        'research': view['research'],
        'victory': view['victory'],
        'turnLifecycle': null,
        'outcome': null,
        'upsertedUnits': <Object?>[],
        'removedUnitIds': <Object?>[],
        'upsertedCities': <Object?>[],
        'removedCityIds': <Object?>[],
        'upsertedArtifacts': <Object?>[],
        'removedArtifactIds': <Object?>[],
        'upsertedFieldImprovements': view['fieldImprovements'],
        'removedFieldImprovementCoordinates': [_unseen],
        'upsertedRoads': view['roads'],
        'removedRoadCoordinates': [_unseen],
        'pendingAction': null,
        'cityFoundingDraft': null,
        'diplomacy': null,
      },
    },
  };
}
