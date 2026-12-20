import '../read_model/research_view.dart';

/// Screen coordinates only. Edges and availability always come from the query.
/// A partial catalog uses dependency depth so it doesn't leave empty pages.
final class ResearchTreeLayout {
  ResearchTreeLayout._(Map<TechnologyIdView, (int, int)> positions)
    : positions = Map.unmodifiable(positions);

  final Map<TechnologyIdView, (int, int)> positions;

  static ResearchTreeLayout? fromOptions(List<ResearchOptionView> options) {
    final byId = {for (final option in options) option.technology: option};
    if (byId.length != options.length) return null;
    final depths = <TechnologyIdView, int>{};
    final visiting = <TechnologyIdView>{};
    for (final option in options) {
      if (_depth(option.technology, byId, depths, visiting) == null) {
        return null;
      }
    }
    if (byId.length == _board.length && byId.keys.every(_board.containsKey)) {
      return ResearchTreeLayout._(_board);
    }

    final nextRow = <int, int>{};
    final positions = <TechnologyIdView, (int, int)>{};
    for (final option in options) {
      final column = depths[option.technology]!;
      final row = nextRow[column] ?? 0;
      positions[option.technology] = (column, row);
      nextRow[column] = row + 1;
    }
    return ResearchTreeLayout._(positions);
  }
}

int? _depth(
  TechnologyIdView id,
  Map<TechnologyIdView, ResearchOptionView> options,
  Map<TechnologyIdView, int> depths,
  Set<TechnologyIdView> visiting,
) {
  if (depths.containsKey(id)) return depths[id];
  final option = options[id];
  if (option == null || !visiting.add(id)) return null;
  var depth = 0;
  for (final parent in option.prerequisites) {
    final parentDepth = _depth(parent, options, depths, visiting);
    if (parentDepth == null) return null;
    if (depth <= parentDepth) depth = parentDepth + 1;
  }
  visiting.remove(id);
  depths[id] = depth;
  return depth;
}

// The archive places related technologies in lanes, leaving space between
// branches. Only recommendations carry catalog coordinates in a query.
const _board = <TechnologyIdView, (int, int)>{
  TechnologyIdView.agriculture: (0, 0),
  TechnologyIdView.mining: (0, 4),
  TechnologyIdView.hunting: (0, 8),
  TechnologyIdView.animalHusbandry: (1, 0),
  TechnologyIdView.trade: (1, 1),
  TechnologyIdView.writing: (1, 2),
  TechnologyIdView.woodworking: (1, 4),
  TechnologyIdView.craftsmanship: (1, 5),
  TechnologyIdView.fishing: (1, 9),
  TechnologyIdView.storage: (2, 0),
  TechnologyIdView.waterEngineering: (2, 1),
  TechnologyIdView.advancedTrade: (2, 2),
  TechnologyIdView.mathematics: (2, 3),
  TechnologyIdView.stoneworking: (2, 4),
  TechnologyIdView.construction: (2, 5),
  TechnologyIdView.medicine: (2, 6),
  TechnologyIdView.militaryOrganization: (2, 8),
  TechnologyIdView.navigation: (2, 9),
  TechnologyIdView.irrigation: (3, 0),
  TechnologyIdView.administration: (3, 1),
  TechnologyIdView.banking: (3, 2),
  TechnologyIdView.metallurgy: (3, 4),
  TechnologyIdView.engineering: (3, 5),
  TechnologyIdView.guilds: (3, 6),
  TechnologyIdView.horsebackRiding: (3, 8),
  TechnologyIdView.logistics: (3, 9),
  TechnologyIdView.shipbuilding: (3, 10),
  TechnologyIdView.cartography: (3, 11),
  TechnologyIdView.education: (4, 0),
  TechnologyIdView.civilService: (4, 1),
  TechnologyIdView.economy: (4, 2),
  TechnologyIdView.law: (4, 3),
  TechnologyIdView.ironWorking: (4, 4),
  TechnologyIdView.coalMining: (4, 5),
  TechnologyIdView.machinery: (4, 6),
  TechnologyIdView.fortifications: (4, 8),
  TechnologyIdView.tactics: (4, 9),
  TechnologyIdView.siegecraft: (4, 10),
  TechnologyIdView.urbanization: (5, 0),
  TechnologyIdView.bureaucracy: (5, 1),
  TechnologyIdView.specialization: (5, 2),
  TechnologyIdView.steel: (5, 4),
  TechnologyIdView.urbanPlanning: (5, 5),
  TechnologyIdView.nationalism: (5, 8),
  TechnologyIdView.strategy: (5, 9),
  TechnologyIdView.navalDoctrine: (5, 11),
  TechnologyIdView.scientificMethod: (6, 0),
  TechnologyIdView.steamPower: (6, 4),
  TechnologyIdView.electricity: (7, 1),
  TechnologyIdView.combustion: (7, 4),
  TechnologyIdView.flight: (8, 2),
  TechnologyIdView.massProduction: (8, 5),
  TechnologyIdView.nuclearPhysics: (9, 0),
  TechnologyIdView.radio: (9, 2),
};
