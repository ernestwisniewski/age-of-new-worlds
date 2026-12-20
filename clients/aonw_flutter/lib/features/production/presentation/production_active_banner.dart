import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/production_view.dart';
import 'production_copy.dart';

final class ProductionActiveBanner extends StatelessWidget {
  const ProductionActiveBanner({
    required this.options,
    required this.enabled,
    required this.onAction,
    this.treasury,
    super.key,
  });

  final ProductionOptionsView options;
  final bool enabled;
  final ValueChanged<ProductionActionView> onAction;
  final int? treasury;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final current = options.currentOption;
    if (current == null) return const SizedBox.shrink();
    final target = current.target;
    return Container(
      key: const ValueKey('production-active-banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AonwColorTokens.background.withAlpha(132),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _status(copy, current),
          const SizedBox(height: 7),
          if (target is ProjectProductionTargetView)
            Text(
              copy.output(target, current.forecast.projectOutput!),
              style: AonwTextStyles.bodySmall,
            )
          else ...[
            _progress(copy, current),
            _rush(context, copy, current),
          ],
        ],
      ),
    );
  }

  Widget _status(ProductionCopy copy, ProductionOptionView option) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    runSpacing: 4,
    children: [
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            copy.text(ProductionText.inProgress).toUpperCase(),
            style: AonwTextStyles.labelSmall,
          ),
          Text(copy.target(option.target), style: AonwTextStyles.bodyStrong),
        ],
      ),
      Text(
        copy.estimate(option.forecast),
        style: AonwTextStyles.bodySmall.copyWith(
          color: option.forecast.spawnBlocked
              ? AonwColorTokens.warning
              : AonwColorTokens.textMuted,
        ),
      ),
    ],
  );

  Widget _progress(ProductionCopy copy, ProductionOptionView option) {
    final invested = option.forecast.investedProduction;
    final progress = copy.progress(invested, option.cost);
    return LinearProgressIndicator(
      value: (invested / option.cost).clamp(0.0, 1.0),
      color: AonwColorTokens.brand,
      backgroundColor: AonwColorTokens.brandDark.withAlpha(86),
      semanticsLabel: '${copy.target(option.target)}. $progress',
      borderRadius: BorderRadius.circular(3),
      minHeight: 5,
    );
  }

  Widget _rush(
    BuildContext context,
    ProductionCopy copy,
    ProductionOptionView option,
  ) {
    final quote = options.rushQuote;
    final blocker = copy.rejection(quote.blocker);
    final status = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          copy.progress(option.forecast.investedProduction, option.cost),
          style: AonwTextStyles.bodySmall,
        ),
        if (treasury case final gold?)
          Text(
            copy.treasury(gold),
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.textMuted,
            ),
          ),
        if (blocker != null)
          Text(
            blocker,
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.warning,
            ),
          ),
      ],
    );
    final action = FocusTraversalOrder(
      order: const NumericFocusOrder(20),
      child: _button(copy, quote),
    );
    final size = MediaQuery.textScalerOf(context).scale(280);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: LayoutBuilder(
        builder: (context, bounds) => bounds.maxWidth < size
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [status, const SizedBox(height: 6), action],
              )
            : Row(
                children: [
                  Expanded(flex: 2, child: status),
                  const SizedBox(width: 10),
                  Flexible(
                    flex: 3,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: action,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _button(ProductionCopy copy, ProductionRushQuoteView quote) =>
      OutlinedButton.icon(
        key: const ValueKey('production-rush'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: AonwColorTokens.brand.withAlpha(220),
          foregroundColor: AonwColorTokens.background,
          disabledBackgroundColor: Colors.white.withAlpha(12),
          disabledForegroundColor: AonwColorTokens.textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
        onPressed: enabled && quote.blocker == null
            ? () => onAction(RushProductionActionView(cityId: options.cityId))
            : null,
        icon: const Icon(Icons.bolt_rounded, size: 18),
        label: Text(
          quote.production > 0
              ? copy.rush(quote.production, quote.goldCost)
              : copy.text(ProductionText.rush),
        ),
      );
}
