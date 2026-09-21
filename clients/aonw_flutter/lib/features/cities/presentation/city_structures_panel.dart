import 'package:flutter/material.dart';

import '../../production/presentation/production_copy.dart';
import '../../production/presentation/production_target_artwork.dart';
import '../../production/read_model/production_view.dart';
import 'city_copy.dart';
import 'city_inspection_panel.dart';

final class CityStructuresPanel extends StatelessWidget {
  const CityStructuresPanel({
    required this.cityName,
    required this.options,
    required this.onInspect,
    required this.onClose,
    super.key,
  });

  final String cityName;
  final ProductionOptionsView options;
  final ValueChanged<ProductionTargetView> onInspect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final production = ProductionCopy.of(context);
    final completed = [...options.buildings, ...options.wonders]
        .where((option) => option.availability.completedInCity)
        .toList(growable: false);
    return CityInspectionPanel(
      title: '${copy.text(CityText.completedStructures)} · $cityName',
      onClose: onClose,
      closeKey: const ValueKey('close-city-structures'),
      scrollBeforeFocus: false,
      slivers: [
        if (completed.isEmpty)
          SliverToBoxAdapter(
            child: Text(copy.text(CityText.noCompletedStructures)),
          )
        else
          SliverList.builder(
            itemCount: completed.length,
            itemBuilder: (context, index) {
              final target = completed[index].target;
              return ListTile(
                key: ValueKey(('city-structure', target)),
                leading: ProductionTargetArtwork(target: target),
                title: Text(production.target(target)),
                subtitle: Text(production.text(ProductionText.completed)),
                trailing: const Icon(Icons.info_outline),
                onTap: () => onInspect(target),
              );
            },
          ),
      ],
    );
  }
}
