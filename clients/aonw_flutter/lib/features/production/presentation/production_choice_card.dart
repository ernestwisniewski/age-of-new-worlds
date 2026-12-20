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

  bool get _locked => (blocker ?? option.blocker) != null;
  bool get _finite => option.target is! ProjectProductionTargetView;

  // A multi-resource unit can change its allocation while staying active.
  VoidCallback? get _action =>
      active && resourcePicker == null ? null : onProduce;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final copy = ProductionCopy.of(context);
      final width = constraints.maxWidth;
      final compact = width < 480;
      final stacked =
          width < 310 ||
          MediaQuery.textScalerOf(context).scale(12) > 15 ||
          (resourcePicker != null && width < 520);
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
              child: Row(
                children: [
                  _artwork(compact),
                  SizedBox(width: compact ? 9 : 12),
                  Expanded(child: _caption(copy, compact, stacked)),
                  if (!stacked) ...[
                    const SizedBox(width: 4),
                    _actions(copy, compact),
                  ],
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

  Widget _caption(ProductionCopy copy, bool compact, bool stacked) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        copy.target(option.target),
        style: AonwTextStyles.body.copyWith(
          color: _locked
              ? AonwColorTokens.textMuted
              : AonwColorTokens.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      SizedBox(height: compact ? 4 : 6),
      _metadata(copy, compact),
      if (active && _finite) _progress(),
      if (resourcePicker case final picker?)
        Padding(padding: const EdgeInsets.only(top: 8), child: picker),
      if (stacked)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: _actions(copy, compact),
        ),
    ],
  );

  Widget _metadata(ProductionCopy copy, bool compact) {
    final reason = copy.rejection(blocker ?? option.blocker);
    final requirement = copy.technologyRequirement(option.availability);
    final target = option.target;
    Widget pill(String text, {Color? accent}) =>
        _MetaPill(text, compact: compact, accent: accent);
    return Wrap(
      spacing: compact ? 6 : 8,
      runSpacing: 4,
      children: [
        if (target is ProjectProductionTargetView)
          pill(copy.output(target, option.forecast.projectOutput!))
        else ...[
          pill('${copy.text(ProductionText.cost)} ${option.cost}'),
          pill(copy.estimate(option.forecast)),
        ],
        if (resourceCost case final cost?)
          pill(cost, accent: AonwColorTokens.brand),
        if (active && _finite)
          pill(
            '${option.forecast.investedProduction}/${option.cost}',
            accent: AonwColorTokens.brand,
          ),
        if (requirement != null)
          pill(requirement, accent: AonwColorTokens.warning),
        if (reason != null) pill(reason, accent: AonwColorTokens.warning),
      ],
    );
  }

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
        textStyle: AonwTextStyles.actionLabel.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        semanticsLabel: '${copy.target(option.target)}. $label',
      ),
    );
    final reason = copy.rejection(blocker ?? option.blocker);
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
              size: 16,
              color: AonwColorTokens.textSecondary,
            ),
          ),
        ),
      _produce(copy, compact),
    ],
  );
}

final class _MetaPill extends StatelessWidget {
  const _MetaPill(this.text, {required this.compact, this.accent});

  final String text;
  final bool compact;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? Colors.white;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 7,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(accent == null ? 10 : 28),
        border: Border.all(color: color.withAlpha(accent == null ? 28 : 100)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: AonwTextStyles.bodySmall.copyWith(
          color: accent ?? AonwColorTokens.textMuted,
          fontSize: compact ? 10 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
