part of 'protocol_query.dart';

enum AonwResearchRecommendationReason {
  boost,
  workerYields,
  unlocks,
  effects,
  nearCompletion;

  factory AonwResearchRecommendationReason.fromJson(Object? source) {
    final name = readString(source, 'research recommendation reason');
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw FormatException(
        'Unknown research recommendation reason $name.',
      ),
    );
  }
}

final class AonwResearchRecommendation {
  AonwResearchRecommendation({
    required this.technology,
    required this.catalogColumn,
    required this.catalogRow,
    required this.score,
    required this.turnsRemaining,
    required List<AonwResearchRecommendationReason> reasons,
  }) : reasons = List.unmodifiable(reasons);

  factory AonwResearchRecommendation.fromJson(Object? source) {
    final value = readObject(source, 'research recommendation');
    requireKeys(value, const {
      'technologyId',
      'catalogColumn',
      'catalogRow',
      'score',
      'turnsRemaining',
      'reasons',
    }, 'research recommendation');
    final column = readUnsigned(
      value['catalogColumn'],
      'research catalog column',
    );
    final row = readUnsigned(value['catalogRow'], 'research catalog row');
    final rawReasons = value['reasons'];
    if (rawReasons is List &&
        rawReasons.length > AonwResearchRecommendationReason.values.length) {
      throw const FormatException('Too many recommendation reasons.');
    }
    final reasons = readList(
      rawReasons,
      'recommendation reasons',
      (item, _) => AonwResearchRecommendationReason.fromJson(item),
    );
    if (column > 0xff ||
        row > 0xff ||
        reasons.length > AonwResearchRecommendationReason.values.length ||
        reasons.toSet().length != reasons.length) {
      throw const FormatException('Invalid research recommendation details.');
    }
    return AonwResearchRecommendation(
      technology: AonwTechnologyId.fromJson(value['technologyId']),
      catalogColumn: column,
      catalogRow: row,
      score: readInt(value['score'], 'recommendation score'),
      turnsRemaining: _researchOptionTurns(value['turnsRemaining']),
      reasons: reasons,
    );
  }

  final AonwTechnologyId technology;
  final int catalogColumn;
  final int catalogRow;
  final int score;
  final int? turnsRemaining;
  final List<AonwResearchRecommendationReason> reasons;
}

List<AonwResearchRecommendation> _researchRecommendations(Object? source) {
  if (source is List && source.length > AonwTechnologyId.values.length) {
    throw const FormatException('Too many research recommendations.');
  }
  final entries = readList(
    source,
    'research recommendations',
    (item, _) => AonwResearchRecommendation.fromJson(item),
  );
  if (entries.map((entry) => entry.technology).toSet().length !=
      entries.length) {
    throw const FormatException('Invalid research recommendation list.');
  }
  return entries;
}
