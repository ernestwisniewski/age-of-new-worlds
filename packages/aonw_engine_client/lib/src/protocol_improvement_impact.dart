part of 'protocol_query.dart';

/// Tile bonus at stake, independent of how a city assigns its population.
/// Only an owner's repair may disclose a recoverable strategic deposit.
final class AonwImprovementImpact {
  const AonwImprovementImpact({
    required this.repair,
    required this.improvement,
    required this.yields,
    this.resource,
    this.amountPerTurn = 0,
  });

  factory AonwImprovementImpact.fromJson(Object? source) {
    final value = readObject(source, 'improvement impact');
    final amount = readUnsigned(value['amountPerTurn'], 'strategic production');
    requireKeys(value, {
      'action',
      'improvement',
      'yields',
      'amountPerTurn',
      if (amount > 0) 'resource',
    }, 'improvement impact');
    final repair = switch (value['action']) {
      'repair' => true,
      'pillage' => false,
      _ => throw const FormatException('Unknown improvement action.'),
    };
    final kind = AonwFieldImprovementKind.fromJson(value['improvement']);
    final yields = _tileBonus(kind, value['yields']);
    final resource = amount == 0
        ? null
        : AonwResourceType.fromJson(value['resource']);
    if (resource != null &&
        (!repair || amount != 1 || !_matches(kind, resource))) {
      throw const FormatException('Inconsistent strategic production.');
    }
    return AonwImprovementImpact(
      repair: repair,
      improvement: kind,
      yields: yields,
      resource: resource,
      amountPerTurn: amount,
    );
  }

  final bool repair;
  final AonwFieldImprovementKind improvement;
  final AonwYieldValue yields;
  final AonwResourceType? resource;
  final int amountPerTurn;

  static AonwYieldValue _tileBonus(
    AonwFieldImprovementKind kind,
    Object? source,
  ) {
    final yields = AonwYieldValue.fromJson(source);
    if (!kind.supportsPillage ||
        [
          yields.food,
          yields.production,
          yields.gold,
          yields.defense,
        ].any((v) => v < 0 || v > 0xffffffff)) {
      throw const FormatException('Inconsistent improvement bonus.');
    }
    return yields;
  }

  static bool _matches(
    AonwFieldImprovementKind kind,
    AonwResourceType resource,
  ) => switch ((kind, resource)) {
    (AonwFieldImprovementKind.oilWell, AonwResourceType.oil) ||
    (AonwFieldImprovementKind.bauxiteMine, AonwResourceType.aluminium) => true,
    _ => false,
  };
}
