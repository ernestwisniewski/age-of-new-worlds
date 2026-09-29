import '../read_model/production_view.dart';
import 'production_copy.dart';

final class ProductionCatalogFilter {
  ProductionCatalogFilter(
    ProductionOptionsView options,
    ProductionCopy copy,
    String query,
  ) {
    bool matches(ProductionTargetView target) =>
        productionNameMatches(copy.target(target), query);
    buildings = options.buildings
        .where((option) => matches(option.target))
        .toList();
    units = options.units.where((unit) => matches(unit.option.target)).toList();
    projects = options.projects
        .where((option) => matches(option.target))
        .toList();
    wonders = options.wonders
        .where((option) => matches(option.target))
        .toList();
    specializations = options.specializations
        .where(
          (option) => productionNameMatches(
            copy.cityContent(option.specialization),
            query,
          ),
        )
        .toList();
  }

  late final List<ProductionOptionView> buildings;
  late final List<UnitProductionOptionView> units;
  late final List<ProductionOptionView> projects;
  late final List<ProductionOptionView> wonders;
  late final List<CitySpecializationOptionView> specializations;

  bool get isEmpty => [
    buildings,
    units,
    projects,
    wonders,
    specializations,
  ].every((items) => items.isEmpty);
}

/// Matches displayed names, never raw content IDs. Whitespace-separated words
/// can be entered in any order; locale changes re-evaluate the displayed copy.
bool productionNameMatches(String name, String query) {
  final normalized = name.toLowerCase();
  return query
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .every(normalized.contains);
}
