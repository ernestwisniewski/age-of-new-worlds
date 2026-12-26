import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/city_state.dart';
import '../read_model/city_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';
import 'city_growth_warning.dart';
import 'city_turn_overview.dart';

/// Automatically worked tiles can be replaced without unpinning another tile.
final class CityWorkedTiles extends StatelessWidget {
  const CityWorkedTiles({required this.inspection, this.change, super.key});

  final CityInspectionView inspection;
  final CityWorkedChange? change;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final worked = inspection.workedHexes;
    final pinned = worked.selectedHexes.toSet();
    final automatic = worked.effectiveHexes
        .where((hex) => !pinned.contains(hex))
        .length;
    final hint = _hint(worked);
    return Column(
      key: const ValueKey('city-worked-tiles'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        if (change case final result?) _ChangeSummary(change: result),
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
        if (inspection.economy.growth.issue case final issue?
            when issue != CityGrowthIssue.food || hint != CityText.noTiles)
          CityGrowthWarning(issue: issue),
        if (inspection.tileContributions.isNotEmpty)
          Text(
            copy.text(CityText.currentTileOutput),
            style: AonwTextStyles.bodySmall,
          ),
      ],
    );
  }

  CityText _hint(CityWorkedHexOptionsView worked) => switch (worked) {
    _ when worked.limit <= 0 || worked.availableHexes.isEmpty =>
      CityText.noTiles,
    _ when worked.selectedHexes.length >= worked.limit => CityText.pinLimit,
    _ => CityText.pinTiles,
  };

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

final class _ChangeSummary extends StatelessWidget {
  const _ChangeSummary({required this.change});

  final CityWorkedChange change;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final numbers = CityEconomyCopy.of(context);
    final metrics = [
      (copy.text(CityText.food), change.food),
      (copy.text(CityText.production), change.production),
      (copy.text(CityText.gold), change.gold),
      (context.aonwL10n.empireText('science'), change.science),
      (copy.text(CityText.defense), change.defense),
    ].where((metric) => metric.$2 != 0);
    return Semantics(
      key: const ValueKey('worked-tile-change'),
      liveRegion: true,
      container: true,
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            copy.text(
              change.pinned ? CityText.tilePinned : CityText.tileUnpinned,
            ),
            style: AonwTextStyles.bodyStrong,
          ),
          if (metrics.isEmpty)
            Text(
              copy.text(CityText.outputUnchanged),
              style: AonwTextStyles.body,
            ),
          for (final (label, amount) in metrics)
            Text(
              '$label ${numbers.signed(amount)}',
              style: AonwTextStyles.bodyStrong.copyWith(
                color: amount > 0
                    ? AonwColorTokens.successLight
                    : AonwMapStyle.dangerText,
              ),
            ),
        ],
      ),
    );
  }
}
