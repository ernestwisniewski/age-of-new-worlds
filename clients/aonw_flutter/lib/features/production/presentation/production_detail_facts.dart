import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../read_model/production_details_view.dart';
import '../read_model/production_view.dart';
import 'production_copy.dart';
import 'production_detail_copy.dart';

/// The four catalog facts use the current inspection, including any rejection
/// or special forecast from the engine. Units also show their movement budget.
final class ProductionDetailFacts extends StatelessWidget {
  const ProductionDetailFacts({
    required this.details,
    required this.active,
    super.key,
  });

  final ProductionDetailsView details;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final text = context.aonwL10n;
    final value = details.option;
    final forecast = value.forecast;
    final reason = copy.rejection(value.blocker);
    final completed = value.availability.completedInCity;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _fact(text.technologyDetailsStatus, _status(copy, text)),
          _fact(
            text.technologyDetailsCost,
            text.cityProductionCostShort(value.cost),
          ),
          if (details.effects case UnitProductionDetailsView(
            :final maximumMovementUnits,
          ))
            _fact(
              text.unitDetailsMovement,
              text.unitDetailsMovementPerTurn(
                ProductionDetailCopy.of(
                  context,
                ).number(maximumMovementUnits / 2),
              ),
            ),
          _fact(text.technologyDetailsProgress, _progress(copy, text)),
          _fact(
            text.unitDetailsPace,
            text.cityProductionPaceShort(forecast.productionPerTurn),
          ),
          if (!completed && reason != null)
            SizedBox(
              width: double.infinity,
              child: Text(reason, style: AonwTextStyles.bodySmall),
            ),
        ],
      ),
    );
  }

  String _status(ProductionCopy copy, AonwLocalizations text) {
    final option = details.option;
    if (option.availability.completedInCity) {
      return copy.text(ProductionText.completed);
    }
    if (active) return copy.text(ProductionText.inProgress);
    if (option.blocker != null) return text.productionButtonLocked;
    return option.target is UnitProductionTargetView
        ? text.cityProductionAvailableUnitLabel
        : text.cityProductionAvailableLabel;
  }

  String _progress(ProductionCopy copy, AonwLocalizations text) {
    final option = details.option;
    final forecast = option.forecast;
    final amount = '${forecast.investedProduction}/${option.cost}';
    if (option.availability.completedInCity) return amount;
    final turns = forecast.estimatedTurns;
    final eta =
        turns != null &&
            turns > 0 &&
            !forecast.spawnBlocked &&
            forecast.projectOutput == null
        ? text.moveTurnCost(turns)
        : copy.estimate(forecast);
    return '$amount • $eta';
  }

  Widget _fact(String label, String value) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(120),
        border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: AonwTextStyles.toolbarLabel.copyWith(
                color: AonwColorTokens.textMuted,
                fontSize: 8.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: AonwTextStyles.bodySmall.copyWith(
                color: AonwColorTokens.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
