import 'dart:math' as math;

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
import 'production_detail_facts.dart';
import 'production_target_artwork.dart';
import 'production_unit_details.dart';
import 'production_wonder_details.dart';

final class ProductionTargetDetails extends StatelessWidget {
  const ProductionTargetDetails({
    required this.inspection,
    required this.onClose,
    required this.onRetry,
    this.comparison,
    this.inline = false,
    this.active = false,
    super.key,
  });

  final ProductionInspectionState inspection;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final Widget? comparison;
  final bool inline;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final size = MediaQuery.sizeOf(context);
    final compact = inline && size.width < 480;
    final maxHeight = inline
        ? (compact ? 560.0 : 640.0)
        : math.min(640.0, size.height * .78);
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
                : Colors.transparent,
            onDismiss: onClose,
          ),
          SafeArea(
            minimum: inline
                ? EdgeInsets.all(compact ? 8 : 14)
                : EdgeInsets.zero,
            child: Align(
              alignment: inline ? Alignment.topCenter : Alignment.center,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: compact ? double.infinity : 560,
                  maxHeight: maxHeight,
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
    final unit = inspection.target is UnitProductionTargetView;
    final header = AonwDetailsHeader(
      title: copy.target(inspection.target),
      subtitle: switch (inspection.target) {
        BuildingProductionTargetView() => l10n.productionCategoryBuilding,
        UnitProductionTargetView() => l10n.productionCategoryUnit,
        WonderProductionTargetView() => l10n.productionCategoryWonder,
        ProjectProductionTargetView() => copy.text(ProductionText.details),
      },
      artworkSize: unit ? 34 : 56,
      artwork: ProductionTargetArtwork(
        target: inspection.target,
        size: unit ? 30 : 50,
      ),
      onClose: onClose,
      closeKey: const ValueKey('close-production-details'),
      stacked: bounds.maxWidth < text.scale(300),
    );
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?comparison,
        Text(
          copy.description(inspection.target),
          style: AonwTextStyles.body.copyWith(
            color: AonwColorTokens.textPrimary,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 14),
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
        if (inspection.details case final details?) ...[
          ProductionDetailFacts(details: details, active: active),
          _effects(details),
        ],
      ],
    );
  }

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
