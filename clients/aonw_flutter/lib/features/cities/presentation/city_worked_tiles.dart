import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/city_view.dart';
import 'city_copy.dart';
import 'city_turn_overview.dart';

/// Automatically worked tiles can be replaced without unpinning another tile.
final class CityWorkedTiles extends StatelessWidget {
  const CityWorkedTiles({required this.inspection, super.key});

  final CityInspectionView inspection;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final worked = inspection.workedHexes;
    final pinned = worked.selectedHexes.toSet();
    final automatic = worked.effectiveHexes
        .where((hex) => !pinned.contains(hex))
        .length;
    final hint = switch (worked) {
      _ when worked.limit <= 0 || worked.availableHexes.isEmpty =>
        CityText.noTiles,
      _ when pinned.length >= worked.limit => CityText.pinLimit,
      _ => CityText.pinTiles,
    };
    return Column(
      key: const ValueKey('city-worked-tiles'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            _count(
              Icons.push_pin_rounded,
              AonwMapStyle.gold,
              '${copy.text(CityText.pinned)} ${pinned.length}/${worked.limit}',
            ),
            _count(
              Icons.autorenew_rounded,
              AonwColorTokens.successLight,
              '${copy.text(CityText.automatic)} $automatic',
            ),
          ],
        ),
        Text(copy.text(hint), style: AonwTextStyles.body),
        CityTurnIncome(economy: inspection.economy),
      ],
    );
  }

  Widget _count(IconData icon, Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Icon(icon, size: 18, color: color),
      Flexible(
        child: Text(
          label,
          style: AonwTextStyles.commandLabel.copyWith(color: color),
        ),
      ),
    ],
  );
}
