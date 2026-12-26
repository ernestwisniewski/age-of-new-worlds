import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/production_view.dart';
import 'production_copy.dart';
import 'production_target_artwork.dart';

final class ProductionChoiceCard extends StatelessWidget {
  const ProductionChoiceCard({
    required this.option,
    required this.active,
    required this.onProduce,
    this.onDetails,
    this.resourceCost,
    this.resourcePicker,
    this.blocker,
    super.key,
  });

  final ProductionOptionView option;
  final bool active;
  final VoidCallback? onProduce;
  final VoidCallback? onDetails;
  final String? resourceCost;
  final Widget? resourcePicker;
  final ProductionRejectionCodeView? blocker;

  ProductionRejectionCodeView? get _rejection => blocker ?? option.blocker;
  bool get _locked => _rejection != null;
  bool get _finite => option.target is! ProjectProductionTargetView;

  // A multi-resource unit can change its allocation while staying active.
  VoidCallback? get _action =>
      active && resourcePicker == null ? null : onProduce;

  bool _stackActions(BuildContext context, double width) =>
      width < 310 ||
      MediaQuery.textScalerOf(context).scale(12) > 15 ||
      (resourcePicker != null && width < 520);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final copy = ProductionCopy.of(context);
      final width = constraints.maxWidth;
      final compact = width < 480;
      final stacked = _stackActions(context, width);
      return Padding(
        padding: EdgeInsets.only(bottom: compact ? 6 : 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(7),
            onTap: _action,
            canRequestFocus: false,
            excludeFromSemantics: true,
            child: Container(
              padding: EdgeInsets.all(compact ? 8 : 10),
              decoration: _decoration(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _artwork(compact),
                      SizedBox(width: compact ? 9 : 12),
                      Expanded(child: _heading(copy)),
                      if (!stacked) ...[
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: width * .46),
                          child: _actions(copy, compact),
                        ),
                      ],
                    ],
                  ),
                  ..._summary(copy),
                  if (active && _finite) _progress(),
                  if (resourcePicker case final picker?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: picker,
                    ),
                  if (stacked)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _actions(copy, compact),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  BoxDecoration _decoration() => BoxDecoration(
    color: active
        ? AonwColorTokens.brandDark.withAlpha(70)
        : AonwColorTokens.background.withAlpha(_locked ? 82 : 150),
    border: Border.all(
      color: active
          ? AonwColorTokens.brand
          : AonwColorTokens.brand.withAlpha(_locked ? 86 : 180),
    ),
    borderRadius: BorderRadius.circular(7),
  );

  Widget _artwork(bool compact) => Container(
    width: compact ? 42 : 52,
    height: compact ? 42 : 52,
    decoration: BoxDecoration(
      color: AonwColorTokens.chipSurface,
      border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Center(
      child: ProductionTargetArtwork(
        target: option.target,
        size: compact ? 38 : 46,
      ),
    ),
  );

  Widget _heading(ProductionCopy copy) {
    final target = option.target;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AonwSpacing.sm,
          runSpacing: AonwSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              copy.target(target),
              style: AonwTextStyles.commandLabel.copyWith(
                fontSize: 16,
                color: _locked
                    ? AonwColorTokens.textMuted
                    : AonwColorTokens.textBright,
              ),
            ),
            Text(
              target is ProjectProductionTargetView
                  ? copy.output(target, option.forecast.projectOutput!)
                  : copy.estimate(option.forecast),
              style: AonwTextStyles.commandLabel.copyWith(
                color: option.forecast.spawnBlocked
                    ? AonwColorTokens.warning
                    : AonwColorTokens.scienceAccent,
              ),
            ),
          ],
        ),
        if (_finite) ...[
          const SizedBox(height: AonwSpacing.xs),
          Wrap(
            spacing: AonwSpacing.sm,
            runSpacing: AonwSpacing.xs,
            children: [
              Text(
                '${copy.text(ProductionText.cost)} ${option.cost}',
                style: AonwTextStyles.bodySmall,
              ),
              if (resourceCost case final cost?)
                Text(
                  cost,
                  style: AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.brandLight,
                  ),
                ),
              if (active)
                Text(
                  '${option.forecast.investedProduction}/${option.cost}',
                  style: AonwTextStyles.bodyStrong,
                ),
            ],
          ),
        ],
      ],
    );
  }

  bool get _genericRejection => switch (_rejection) {
    ProductionRejectionCodeView.buildingNotAvailable ||
    ProductionRejectionCodeView.unitProductionNotAvailable ||
    ProductionRejectionCodeView.wonderNotAvailable => true,
    _ => false,
  };

  List<Widget> _summary(ProductionCopy copy) {
    final requirement = copy.technologyRequirement(option.availability);
    final reason = copy.rejection(_rejection);
    if (requirement != null || reason != null) {
      return [
        if (requirement != null) _line(requirement, warning: true),
        // Name the missing technology instead of repeating a generic rejection.
        if (reason != null && (requirement == null || !_genericRejection))
          _line(reason, warning: true),
      ];
    }
    if (active || !_finite) return const [];
    final description = copy.description(option.target);
    return [if (description.isNotEmpty) _line(description)];
  }

  Widget _line(String text, {bool warning = false}) => Padding(
    padding: const EdgeInsets.only(top: AonwSpacing.sm),
    child: Text(
      text,
      style: AonwTextStyles.body.copyWith(
        fontSize: 14,
        height: 1.25,
        color: warning ? AonwColorTokens.warning : AonwColorTokens.textPrimary,
      ),
    ),
  );

  Widget _progress() => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: ColoredBox(
      color: AonwColorTokens.brandDark.withAlpha(92),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: (option.forecast.investedProduction / option.cost).clamp(
            0,
            1,
          ),
          child: const ColoredBox(
            color: AonwColorTokens.brand,
            child: SizedBox(height: 4),
          ),
        ),
      ),
    ),
  );

  Widget _produce(ProductionCopy copy, bool compact) {
    final label = copy.text(
      active && _action == null
          ? ProductionText.inProgress
          : ProductionText.produce,
    );
    final button = FilledButton(
      onPressed: _action,
      style: FilledButton.styleFrom(
        minimumSize: Size(compact ? 78 : 92, 48),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: 6,
        ),
        backgroundColor: AonwColorTokens.brand.withAlpha(220),
        foregroundColor: AonwColorTokens.background,
        disabledBackgroundColor: Colors.white.withAlpha(12),
        disabledForegroundColor: AonwColorTokens.textMuted,
        textStyle: AonwTextStyles.commandLabel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        semanticsLabel: '${copy.target(option.target)}. $label',
      ),
    );
    final reason = copy.rejection(_rejection);
    return reason == null ? button : Tooltip(message: reason, child: button);
  }

  Widget _actions(ProductionCopy copy, bool compact) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (onDetails != null)
        IconButton(
          tooltip:
              '${copy.text(ProductionText.details)}: ${copy.target(option.target)}',
          onPressed: onDetails,
          style: IconButton.styleFrom(
            backgroundColor: Colors.transparent,
            side: BorderSide.none,
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(AonwSizes.minimumInteractive),
          ),
          icon: Container(
            width: compact ? 30 : 34,
            height: compact ? 30 : 34,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(14),
              border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Icon(
              Icons.help_outline,
              size: 20,
              color: AonwColorTokens.textSecondary,
            ),
          ),
        ),
      _produce(copy, compact),
    ],
  );
}
