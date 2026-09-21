import 'package:aonw_flutter/features/production/read_model/production_view.dart';

import '../../production/presentation/production_catalog_fixture.dart';

ProductionOptionsView completedStructureOptions() {
  final base = catalogOptions();
  return ProductionOptionsView(
    stamp: base.stamp,
    cityId: base.cityId,
    currentTarget: base.currentTarget,
    investedProduction: base.investedProduction,
    productionOverflow: base.productionOverflow,
    rushQuote: base.rushQuote,
    buildings: base.buildings,
    units: base.units,
    projects: base.projects,
    wonders: [
      ProductionOptionView(
        target: const WonderProductionTargetView('greatLibrary'),
        cost: 30,
        blocker: ProductionRejectionCodeView.wonderNotAvailable,
        availability: const ProductionAvailabilityView(
          requiredTechnology: null,
          technologyUnlocked: true,
          completedInCity: true,
        ),
        forecast: base.buildings.last.forecast,
      ),
    ],
    specializations: base.specializations,
  );
}
