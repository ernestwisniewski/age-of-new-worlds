import 'package:aonw_engine_client/src/protocol_json.dart';
import 'package:aonw_engine_client/src/protocol_research_values.dart';

final class AonwPlayerResearchView {
  AonwPlayerResearchView({
    required this.dominantEra,
    required List<AonwCompletedTechnology> completedTechnologies,
    required this.activeTechnology,
    required this.activeProgress,
    required this.activeEffectiveCost,
    required this.scienceOverflow,
    required this.scienceYield,
  }) : completedTechnologies = List.unmodifiable(completedTechnologies) {
    // The wire order is the canonical technology order, independent of the catalog layout.
    var previous = -1;
    for (final item in completedTechnologies) {
      if (item.technology.index <= previous ||
          item.catalogColumn < 0 ||
          item.catalogColumn > 0xff) {
        throw const FormatException('Invalid completed technology facts.');
      }
      previous = item.technology.index;
    }
  }

  factory AonwPlayerResearchView.empty() => AonwPlayerResearchView(
    dominantEra: AonwTechnologyEra.foundation,
    completedTechnologies: const [],
    activeTechnology: null,
    activeProgress: null,
    activeEffectiveCost: null,
    scienceOverflow: 0,
    scienceYield: AonwScienceYieldBreakdown(
      total: 0,
      byCityId: const {},
      sources: const [],
    ),
  );

  factory AonwPlayerResearchView.fromJson(Object? source) {
    final value = readObject(source, 'player research view');
    requireKeys(value, const {
      'dominantEra',
      'completedTechnologies',
      'activeTechnologyId',
      'activeProgress',
      'activeEffectiveCost',
      'scienceOverflow',
      'scienceYield',
    }, 'player research view');
    final completed = value['completedTechnologies'];
    if (completed is List &&
        completed.length > AonwTechnologyId.values.length) {
      throw const FormatException('Too many completed technologies.');
    }
    return AonwPlayerResearchView(
      dominantEra: AonwTechnologyEra.fromJson(value['dominantEra']),
      completedTechnologies: readList(
        completed,
        'completed technologies',
        (item, _) => AonwCompletedTechnology._fromJson(item),
      ),
      activeTechnology: value['activeTechnologyId'] == null
          ? null
          : AonwTechnologyId.fromJson(value['activeTechnologyId']),
      activeProgress: value['activeProgress'] == null
          ? null
          : readInt(value['activeProgress'], 'active research progress'),
      activeEffectiveCost: value['activeEffectiveCost'] == null
          ? null
          : readInt(
              value['activeEffectiveCost'],
              'active research effective cost',
            ),
      scienceOverflow: readInt(value['scienceOverflow'], 'science overflow'),
      scienceYield: AonwScienceYieldBreakdown.fromJson(value['scienceYield']),
    );
  }

  final AonwTechnologyEra dominantEra;
  final List<AonwCompletedTechnology> completedTechnologies;
  final AonwTechnologyId? activeTechnology;
  final int? activeProgress;
  final int? activeEffectiveCost;
  final int scienceOverflow;
  final AonwScienceYieldBreakdown scienceYield;
}

final class AonwCompletedTechnology {
  const AonwCompletedTechnology({
    required this.technology,
    required this.catalogColumn,
  });

  factory AonwCompletedTechnology._fromJson(Object? source) {
    final value = readObject(source, 'completed technology');
    requireKeys(value, const {
      'technologyId',
      'catalogColumn',
    }, 'completed technology');
    return AonwCompletedTechnology(
      technology: AonwTechnologyId.fromJson(value['technologyId']),
      catalogColumn: readUnsigned(
        value['catalogColumn'],
        'technology catalog column',
      ),
    );
  }

  final AonwTechnologyId technology;
  final int catalogColumn;
}
