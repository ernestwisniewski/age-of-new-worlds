import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../design_system/widgets/aonw_modal_action.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../read_model/production_view.dart';
import 'production_copy.dart';
import 'production_target_artwork.dart';

part 'production_change_heading.dart';

/// Compares the selected order with the current one using the same snapshot
/// as the catalog. Only the caller dispatches the confirmed change.
final class ProductionChangeDialog extends StatelessWidget {
  const ProductionChangeDialog({
    required this.cityName,
    required this.options,
    required this.target,
    required this.released,
    required this.allocated,
    required this.freeAfter,
    required this.onConfirm,
    required this.onCancel,
    super.key,
  });

  final String cityName;
  final ProductionOptionsView options;
  final ProductionTargetView target;
  final String released;
  final String allocated;
  final String freeAfter;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: screen.height * 0.86,
        ),
        child: Semantics(
          key: const ValueKey('production-change-dialog'),
          container: true,
          scopesRoute: true,
          explicitChildNodes: true,
          child: AonwModalSurface(child: LayoutBuilder(builder: _layout)),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, BoxConstraints bounds) {
    final l10n = context.aonwL10n;
    final body = _details(context, l10n);
    final actions = _actions(l10n);
    // Keep the footer fixed when possible. A short landscape window or large
    // text must still allow the player to reach both actions.
    final scrollAll =
        bounds.maxHeight < MediaQuery.textScalerOf(context).scale(280);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _header(context, bounds.maxWidth + 4 >= 360, scrollAll),
        const AonwGoldDivider(),
        if (scrollAll)
          body
        else
          Flexible(child: SingleChildScrollView(child: body)),
        const AonwGoldDivider(),
        actions,
      ],
    );
    return scrollAll ? SingleChildScrollView(child: content) : content;
  }

  Widget _header(
    BuildContext context,
    bool diamonds,
    bool scrolls,
  ) => Container(
    constraints: const BoxConstraints(minHeight: 52),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: MediaQuery.highContrastOf(context)
        ? null
        : const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AonwColorTokens.surfaceDeep, AonwColorTokens.surface],
            ),
          ),
    child: Row(
      crossAxisAlignment: scrolls
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (diamonds && !scrolls) ...[_diamond(), const SizedBox(width: 10)],
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _ProductionChangeHeading(
              context.aonwL10n.cityProductionChangeTitle,
            ),
          ),
        ),
        IconButtonTheme(
          data: const IconButtonThemeData(),
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(Icons.close, color: AonwColorTokens.brandLight),
            hoverColor: AonwColorTokens.copper.withAlpha(60),
            onPressed: onCancel,
          ),
        ),
        if (diamonds && !scrolls) ...[const SizedBox(width: 6), _diamond()],
      ],
    ),
  );

  Widget _diamond() => Transform.rotate(
    angle: 0.785398,
    child: const ColoredBox(
      color: AonwColorTokens.brand,
      child: SizedBox.square(dimension: 4),
    ),
  );

  Widget _details(BuildContext context, AonwLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(16),
    child: DefaultTextStyle(
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: .25,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 8,
            children: [
              const AonwToolbarIcon(
                AonwToolbarIconData.city,
                size: 18,
                color: AonwColorTokens.brand,
              ),
              Expanded(child: Text(cityName, style: AonwTextStyles.cardTitle)),
            ],
          ),
          const SizedBox(height: 10),
          _OrderComparison(options: options, target: target),
          // A resource swap can keep the very same unit in production.
          if (!options.isCurrent(target)) ...[
            const SizedBox(height: 12),
            Text(l10n.cityProductionChangeWarning),
          ],
          if (released.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.cityProductionChangeRelease(released)),
          ],
          ..._resourceChange(l10n),
        ],
      ),
    ),
  );

  int get _oilUpkeep {
    if (target is! UnitProductionTargetView) return 0;
    for (final unit in options.units) {
      if (sameProductionTarget(unit.option.target, target)) {
        return unit.oilUpkeep;
      }
    }
    return 0;
  }

  List<Widget> _resourceChange(AonwLocalizations l10n) {
    final upkeep = _oilUpkeep;
    return [
      if (allocated.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(
          upkeep > 0
              ? '${l10n.productionOneTimeCost} · $allocated'
              : l10n.cityProductionChangeAllocate(allocated),
        ),
      ],
      if (freeAfter.isNotEmpty) ...[
        const SizedBox(height: 10),
        Text(
          l10n.cityProductionChangeFreeAfter(freeAfter),
          style: const TextStyle(
            color: AonwColorTokens.brandLight,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
      if (upkeep > 0) ...[
        const SizedBox(height: 6),
        Text(l10n.productionOilUpkeep(upkeep)),
      ],
    ];
  }

  Widget _actions(AonwLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        AonwModalAction(
          buttonKey: const ValueKey('production-change-cancel'),
          label: l10n.cancelDialog.toUpperCase(),
          onPressed: onCancel,
        ),
        AonwModalAction(
          buttonKey: const ValueKey('production-change-confirm'),
          label: l10n.cityProductionChangeAction,
          primary: true,
          onPressed: onConfirm,
        ),
      ],
    ),
  );
}

final class _OrderComparison extends StatelessWidget {
  const _OrderComparison({required this.options, required this.target});

  final ProductionOptionsView options;
  final ProductionTargetView target;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final current = options.currentTarget;
    if (options.isCurrent(target)) {
      return _order(copy, target, ProductionText.inProgress);
    }
    final selected = _order(copy, target, ProductionText.produce);
    if (current == null) return selected;
    final previous = _order(copy, current, ProductionText.current);
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < MediaQuery.textScalerOf(context).scale(440)) {
          return Column(spacing: 8, children: [previous, selected]);
        }
        return Row(
          spacing: 8,
          children: [
            Expanded(child: previous),
            const AonwToolbarIcon(
              AonwToolbarIconData.arrowRight,
              size: 20,
              color: AonwColorTokens.brand,
            ),
            Expanded(child: selected),
          ],
        );
      },
    );
  }

  Widget _order(
    ProductionCopy copy,
    ProductionTargetView order,
    ProductionText label,
  ) {
    final active = label != ProductionText.current;
    final forecast = options.optionFor(order)?.forecast;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: active
            ? AonwColorTokens.chipSurface
            : AonwColorTokens.background,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: AonwColorTokens.brand.withAlpha(active ? 150 : 60),
        ),
      ),
      child: Row(
        spacing: 10,
        children: [
          ProductionTargetArtwork(target: order, size: 42),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(copy.text(label), style: AonwTextStyles.labelSmall),
                Text(
                  copy.target(order),
                  style: AonwTextStyles.bodyStrong.copyWith(fontSize: 15),
                ),
                if (forecast != null)
                  Text(
                    copy.estimate(forecast),
                    style: AonwTextStyles.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
