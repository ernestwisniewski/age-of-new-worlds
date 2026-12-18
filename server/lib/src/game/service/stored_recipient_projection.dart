import 'dart:convert';

part 'stored_recipient_victory.dart';

typedef _Document = Map<String, Object?>;
typedef _Hex = (int, int);

/// Only a live resync may use a fresh Rust projection, and only for the same
/// recipient and state. No persisted document or replay proof is rewritten.
String storedSnapshotForClient(
  String stored, {
  required Map<String, Object?>? Function() projectRecipient,
}) {
  final snapshot = _object(jsonDecode(stored));
  if (!_legacy(snapshot)) return stored;
  _upgradeSnapshot(snapshot);
  final current = projectRecipient();
  if (current != null &&
      !_legacy(current) &&
      _sameStamp(current['stamp'], snapshot['stamp'])) {
    return jsonEncode(current);
  }
  return jsonEncode(snapshot);
}

/// A duplicate belongs to its original revision, which may predate the match
/// head. Its result must only depend on the caller's stored recipient bytes.
String storedOutcomeForClient(String stored, String playerId) {
  final outcome = _object(jsonDecode(stored));
  final recipient = _object(outcome['recipient']);
  final snapshot = _object(recipient['snapshot']);
  final patch = _object(recipient['patch']);
  if (!_legacy(snapshot) && !_legacy(patch)) return stored;
  _fields(outcome, const {'stamp', 'rejection', 'recipient'});
  _fields(recipient, const {
    'recipientPlayerId',
    'snapshot',
    'patch',
    'events',
    'evidence',
  });
  _fields(patch, _patchFields);
  final stamp = _object(outcome['stamp']);
  if (recipient['recipientPlayerId'] != playerId ||
      !_sameStamp(stamp, snapshot['stamp']) ||
      patch['toRevision'] != stamp['revision']) {
    throw const FormatException('Inconsistent historical recipient outcome.');
  }
  final visible = _upgradeSnapshot(snapshot);
  if (patch['economy'] != null) _upgradeEconomy(patch['economy']);
  if (patch['research'] != null) _upgradeResearch(patch['research']);
  if (patch['victory'] != null) _upgradeVictory(patch['victory']);
  patch['upsertedFieldImprovements'] = _improvements(
    patch['upsertedFieldImprovements'],
    visible,
  );
  patch['upsertedRoads'] = _roads(patch['upsertedRoads'], visible);
  if (visible != null) _filterRemovals(patch, visible);
  return jsonEncode(outcome);
}

void _filterRemovals(_Document patch, Set<_Hex> visible) {
  for (final field in const [
    'removedFieldImprovementCoordinates',
    'removedRoadCoordinates',
  ]) {
    patch[field] = [
      for (final coordinate in _array(patch[field]))
        if (visible.contains(_hex(coordinate))) coordinate,
    ];
  }
}

bool _legacy(_Document view) {
  final research = view['research'];
  final victory = view['victory'];
  if (research is _Document && research.containsKey('cityArchitecture')) {
    return true;
  }
  if (victory is _Document &&
      (victory.containsKey('guidance') || victory.containsKey('status'))) {
    return true;
  }
  if (view['economy'] case {'forecast': {'treasuryWarning': _}}) {
    return true;
  }
  return _legacyFeatures(
    view['fieldImprovements'] ?? view['upsertedFieldImprovements'],
  );
}

bool _legacyFeatures(Object? features) {
  return features is List &&
      features.any(
        (value) => value is _Document && value.containsKey('eraColumn'),
      );
}

Set<_Hex>? _upgradeSnapshot(_Document view) {
  _fields(view, _snapshotFields);
  _stamp(view['stamp']);
  _upgradeEconomy(view['economy']);
  _upgradeResearch(view['research']);
  _upgradeVictory(view['victory']);
  final fog = _object(view['fog']);
  final visible = switch (fog['enabled']) {
    false => null,
    true => _array(fog['visibleHexes']).map(_hex).toSet(),
    _ => throw const FormatException('Invalid historical visibility.'),
  };
  view['fieldImprovements'] = _improvements(view['fieldImprovements'], visible);
  view['roads'] = _roads(view['roads'], visible);
  return visible;
}

void _upgradeEconomy(Object? raw) {
  final forecast = _object(_object(raw)['forecast']);
  _fields(forecast, const {
    'treasury',
    'treasuryWarning',
    'cityIncome',
    'projectIncome',
    'grossIncome',
    'netPerTurn',
    'citySources',
    'projectSources',
    'upkeep',
    'stability',
  });
  if (!const {
    'none',
    'negativeBalance',
    'deficitWithinThreeTurns',
  }.contains(forecast.remove('treasuryWarning'))) {
    throw const FormatException('Invalid historical treasury warning.');
  }
}

void _upgradeResearch(Object? raw) {
  final research = _object(raw);
  _fields(research, const {
    'dominantEra',
    'cityArchitecture',
    'activeTechnologyId',
    'activeProgress',
    'activeEffectiveCost',
    'scienceOverflow',
    'scienceYield',
  });
  if (!const {
    'growthCivic',
    'tradeKnowledgeMaritime',
    'militaryFortified',
    'industryModern',
  }.contains(research.remove('cityArchitecture'))) {
    throw const FormatException('Invalid historical city architecture.');
  }
  // Old artwork does not identify any individual unlock. Retain the era.
  research['completedTechnologies'] = const [];
}

List<_Document> _improvements(Object? source, Set<_Hex>? visible) {
  final result = <_Document>[];
  for (final element in _array(source)) {
    final entry = _object(element);
    _fields(entry, const {'coordinate', 'improvement', 'eraColumn'});
    final era = entry.remove('eraColumn');
    if (era is! int || era < 0 || era > 3) {
      throw const FormatException('Invalid historical improvement era.');
    }
    // Old projections cannot prove builder ownership. Omit unseen tiles and
    // never infer foreign development from a previously disclosed atlas index.
    final position = _hex(entry['coordinate']);
    if (visible != null && !visible.contains(position)) continue;
    entry['ownedByRecipient'] = false;
    result.add(entry);
  }
  return result;
}

List<_Document> _roads(Object? source, Set<_Hex>? visible) {
  final result = <_Document>[];
  for (final element in _array(source)) {
    final entry = _object(element);
    _fields(entry, const {'coordinate', 'condition'});
    final position = _hex(entry['coordinate']);
    if (visible == null || visible.contains(position)) result.add(entry);
  }
  return result;
}

_Hex _hex(Object? raw) {
  final value = _object(raw);
  _fields(value, const {'col', 'row'});
  return switch (value) {
    {'col': final int col, 'row': final int row} => (col, row),
    _ => throw const FormatException('Invalid historical coordinate.'),
  };
}

_Document _stamp(Object? raw) {
  final value = _object(raw);
  _fields(value, const {'revision', 'stateDigest', 'mapHash', 'rulesetHash'});
  if (value['revision'] is! int ||
      value['stateDigest'] is! String ||
      value['mapHash'] is! String ||
      value['rulesetHash'] is! String) {
    throw const FormatException('Invalid historical state stamp.');
  }
  return value;
}

bool _sameStamp(Object? left, Object? right) {
  final a = _stamp(left);
  final b = _stamp(right);
  return a.keys.every((key) => a[key] == b[key]);
}

_Document _object(Object? value) {
  if (value is _Document) return value;
  throw const FormatException('Expected a stored recipient object.');
}

List<Object?> _array(Object? value) {
  if (value is List<Object?>) return value;
  throw const FormatException('Expected a stored recipient list.');
}

void _fields(_Document value, Set<String> keys) {
  if (keys.length != value.length || !keys.containsAll(value.keys)) {
    throw const FormatException('Unsupported stored projection fields.');
  }
}

const _snapshotFields = {
  'stamp',
  'turn',
  'turnMode',
  'participants',
  'fog',
  'economy',
  'research',
  'victory',
  'outcome',
  'turnLifecycle',
  'pendingAction',
  'cityFoundingDraft',
  'diplomacy',
  'units',
  'cities',
  'artifacts',
  'fieldImprovements',
  'roads',
};

const _patchFields = {
  'fromRevision',
  'toRevision',
  'turn',
  'turnMode',
  'fog',
  'economy',
  'research',
  'victory',
  'turnLifecycle',
  'outcome',
  'upsertedUnits',
  'removedUnitIds',
  'upsertedCities',
  'removedCityIds',
  'upsertedArtifacts',
  'removedArtifactIds',
  'upsertedFieldImprovements',
  'removedFieldImprovementCoordinates',
  'upsertedRoads',
  'removedRoadCoordinates',
  'pendingAction',
  'cityFoundingDraft',
  'diplomacy',
};
