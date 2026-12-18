part of 'stored_recipient_projection.dart';

void _upgradeVictory(Object? raw) {
  final victory = _object(raw);
  _fields(victory, const {
    'guidance',
    'status',
    'conquestEnabled',
    'dominationEnabled',
    'dominationRequiredControlPercent',
    'dominationRequiredHoldTurns',
    'culturalEnabled',
    'culturalRequiredArtifacts',
    'culturalRequiredHoldTurns',
    'scoreFallbackEnabled',
    'turnLimit',
    'remainingTurns',
    'scoreByPlayerId',
    'domination',
    'ownCultural',
    'mapObjectives',
  });
  _validateOldStatus(_object(victory.remove('status')));
  _validateOldGuidance(_object(victory.remove('guidance')));
  final target = _storedTarget(victory['dominationRequiredControlPercent']);
  for (final entry in _array(victory['domination'])) {
    _upgradeDomination(_object(entry), target);
  }
}

void _validateOldStatus(_Document status) {
  _fields(status, const {'kind', 'critical', 'leaderPlayerId'});
  if (!const {
        'none',
        'conquest',
        'domination',
        'culture',
        'score',
      }.contains(status['kind']) ||
      status['critical'] is! bool ||
      status['leaderPlayerId'] != null && status['leaderPlayerId'] is! String) {
    throw const FormatException('Invalid historical victory status.');
  }
}

void _validateOldGuidance(_Document guidance) {
  _fields(guidance, const {'goal', 'remaining', 'threat'});
  _count(guidance['remaining']);
  if (!const {
    'none',
    'conquest',
    'expandTerritory',
    'holdTerritory',
    'collectArtifacts',
    'holdArtifacts',
    'awaitScore',
    'ready',
  }.contains(guidance['goal'])) {
    throw const FormatException('Invalid historical victory goal.');
  }
  if (guidance['threat'] == null) return;
  final threat = _object(guidance['threat']);
  _fields(threat, const {
    'playerId',
    'level',
    'missingControlHexes',
    'remainingHoldTurns',
  });
  _count(threat['missingControlHexes']);
  _count(threat['remainingHoldTurns']);
  if (threat['playerId'] is! String ||
      !const {'approaching', 'holding', 'imminent'}.contains(threat['level'])) {
    throw const FormatException('Invalid historical domination threat.');
  }
}

int _count(Object? raw) {
  if (raw is int && raw >= 0 && raw <= 0xffffffff) return raw;
  throw const FormatException('Invalid historical victory count.');
}

typedef _Ratio = ({BigInt numerator, BigInt denominator});

/// Recover the ratio disclosed by the old recipient JSON. Decimal arithmetic
/// prevents floating point rounding from shifting a whole-hex boundary.
_Ratio _storedTarget(Object? raw) {
  if (raw is! num || !raw.isFinite || raw <= 0 || raw > 100) {
    throw const FormatException('Invalid historical control percentage.');
  }
  final parts = raw.toString().split('e');
  final exponent = parts.length == 1 ? 0 : int.parse(parts.last);
  final decimal = parts.first.split('.');
  final scale = (decimal.length == 1 ? 0 : decimal.last.length) + 2 - exponent;
  return (
    numerator: BigInt.parse(decimal.join()),
    denominator: BigInt.from(10).pow(scale),
  );
}

/// Only old ledger entries and snapshots without an exact Rust projection
/// need this conversion. It uses counters from that single historical view.
void _upgradeDomination(_Document entry, _Ratio target) {
  _fields(entry, const {
    'playerId',
    'controlledPassableHexes',
    'totalPassableHexes',
    'holdTurns',
  });
  final controlled = _count(entry['controlledPassableHexes']);
  final total = _count(entry['totalPassableHexes']);
  _count(entry['holdTurns']);
  if (entry['playerId'] is! String || controlled > total) {
    throw const FormatException('Invalid historical control counts.');
  }
  final required = BigInt.from(total) * target.numerator;
  final denominator = target.denominator;
  final threshold = (required + denominator - BigInt.one) ~/ denominator;
  entry['missingControlHexes'] = (threshold.toInt() - controlled).clamp(
    0,
    total,
  );
  final reached = BigInt.from(controlled) * denominator;
  entry['targetProgressPercent'] = switch (total) {
    0 => 0,
    _ when reached >= required => 100,
    _ => (reached * BigInt.from(100) ~/ required).toInt(),
  };
}
