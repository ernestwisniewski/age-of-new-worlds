import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_victory_view.dart';
import '../../objectives/presentation/objective_card.dart';
import 'city_inspection_panel.dart';

final class CityObjectivesPanel extends StatelessWidget {
  const CityObjectivesPanel({
    required this.cityName,
    required this.objectives,
    required this.progress,
    required this.playerNames,
    required this.onClose,
    super.key,
  });

  final String cityName;
  final List<MapObjectiveView> objectives;
  final List<MapObjectiveProgressView> progress;
  final Map<String, String> playerNames;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => CityInspectionPanel(
    title: '${context.aonwL10n.objectivesTitle} · $cityName',
    onClose: onClose,
    closeKey: const ValueKey('close-city-objectives'),
    slivers: [
      SliverList.builder(
        itemCount: objectives.length,
        itemBuilder: (context, index) => ObjectiveCard(
          objective: objectives[index],
          progress: progress
              .where((value) => value.objectiveId == objectives[index].id)
              .firstOrNull,
          playerNames: playerNames,
        ),
      ),
    ],
  );
}
