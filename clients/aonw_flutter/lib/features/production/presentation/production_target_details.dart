import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_details_header.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../application/production_inspection_state.dart';
import '../read_model/production_details_view.dart';
import '../read_model/production_view.dart';
import 'production_building_details.dart';
import 'production_copy.dart';
import 'production_target_artwork.dart';
import 'production_unit_details.dart';
import 'production_wonder_details.dart';

final class ProductionTargetDetails extends StatelessWidget {
  const ProductionTargetDetails({
    required this.inspection,
    required this.onClose,
    required this.onRetry,
    this.inline = false,
    super.key,
  });

  final ProductionInspectionState inspection;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    return MapGamepadRegion(
      section: MapHudSection.selectionActions,
      priority: MapGamepadPriority.modal,
      onCancel: onClose,
      scrollBeforeFocus: true,
      child: Stack(
        children: [
          ModalBarrier(
            color: inline
                ? AonwColorTokens.background.withAlpha(188)
                : Colors.black54,
            onDismiss: onClose,
          ),
          SafeArea(
            minimum: inline ? const EdgeInsets.all(14) : EdgeInsets.zero,
            child: Align(
              alignment: inline ? Alignment.topCenter : Alignment.center,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 560,
                  maxHeight: MediaQuery.sizeOf(context).height * 0.82,
                ),
                child: AonwModalSurface(
                  key: const ValueKey('production-target-details'),
                  child: LayoutBuilder(
                    builder: (context, bounds) =>
                        _content(context, copy, bounds),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context,
    ProductionCopy copy,
    BoxConstraints bounds,
  ) {
    final text = MediaQuery.textScalerOf(context);
    final l10n = context.aonwL10n;
    final header = AonwDetailsHeader(
      title: copy.target(inspection.target),
      subtitle: switch (inspection.target) {
        BuildingProductionTargetView() => l10n.productionCategoryBuilding,
        UnitProductionTargetView() => l10n.productionCategoryUnit,
        WonderProductionTargetView() => l10n.productionCategoryWonder,
        ProjectProductionTargetView() => copy.text(ProductionText.details),
      },
      artwork: ProductionTargetArtwork(target: inspection.target, size: 50),
      onClose: onClose,
      closeKey: const ValueKey('close-production-details'),
      stacked: bounds.maxWidth < text.scale(300),
    );
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      child: _body(context, copy),
    );
    const scrollKey = ValueKey('production-details-scroll');
    if (bounds.maxHeight < text.scale(220)) {
      return SingleChildScrollView(
        key: scrollKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [header, body]),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        Flexible(
          child: SingleChildScrollView(key: scrollKey, child: body),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, ProductionCopy copy) {
    final currentOption = inspection.details?.option;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          copy.description(inspection.target),
          style: AonwTextStyles.body.copyWith(
            color: AonwColorTokens.textPrimary,
          ),
        ),
        const SizedBox(height: AonwSpacing.md),
        if (currentOption != null) _facts(copy, currentOption),
        if (inspection.loading)
          AonwProgressIndicator(
            semanticLabel: copy.text(ProductionText.loading),
            compact: true,
          ),
        if (inspection.failure case final failure?) ...[
          Text(copy.failure(failure), style: AonwTextStyles.body),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.aonwL10n.retry),
          ),
        ],
        if (inspection.details case final details?) _effects(details),
      ],
    );
  }

  Widget _facts(ProductionCopy copy, ProductionOptionView value) {
    final reason = copy.rejection(value.blocker);
    return Wrap(
      spacing: AonwSpacing.sm,
      runSpacing: AonwSpacing.sm,
      children: [
        _fact('${copy.text(ProductionText.cost)}: ${value.cost}'),
        _fact(copy.progress(value.forecast.investedProduction, value.cost)),
        _fact(copy.rate(value.forecast.productionPerTurn)),
        _fact(copy.estimate(value.forecast)),
        if (value.availability.completedInCity)
          _fact(copy.text(ProductionText.completed))
        else if (reason != null)
          _fact(reason),
      ],
    );
  }

  Widget _fact(String text) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.background.withAlpha(165),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Text(
        text,
        style: AonwTextStyles.bodySmall.copyWith(
          color: AonwColorTokens.textMuted,
        ),
      ),
    ),
  );

  Widget _effects(ProductionDetailsView value) => switch (value.effects) {
    final BuildingProductionDetailsView effects => ProductionBuildingDetails(
      option: value.option,
      effects: effects,
    ),
    final UnitProductionDetailsView effects => ProductionUnitDetails(
      option: value.option,
      effects: effects,
    ),
    final WonderProductionDetailsView effects => ProductionWonderDetails(
      option: value.option,
      effects: effects,
    ),
    ProjectProductionDetailsView() => const SizedBox.shrink(),
  };
}
