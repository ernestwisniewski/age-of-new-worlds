import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../application/production_state.dart';
import 'production_copy.dart';

final class ProductionHeader extends StatelessWidget {
  const ProductionHeader({
    required this.state,
    required this.cityName,
    required this.treasury,
    required this.onClose,
    this.returnButton,
    super.key,
  });

  final ProductionState state;
  final String? cityName;
  final int? treasury;
  final VoidCallback? onClose;
  final Widget? returnButton;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final compact =
          bounds.maxWidth < 480 || MediaQuery.sizeOf(context).height < 480;
      final size = compact ? 32.0 : 38.0;
      return Container(
        padding: compact
            ? const EdgeInsets.fromLTRB(12, 6, 8, 6)
            : const EdgeInsets.fromLTRB(16, 14, 10, 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AonwColorTokens.chipSurface.withAlpha(230),
              AonwColorTokens.surfaceDeep.withAlpha(235),
            ],
          ),
          border: Border(
            bottom: BorderSide(color: AonwColorTokens.brand.withAlpha(110)),
          ),
        ),
        child: Row(
          children: [
            returnButton ??
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: AonwColorTokens.brand.withAlpha(28),
                    border: Border.all(
                      color: AonwColorTokens.brand.withAlpha(110),
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Center(
                    child: AonwToolbarIcon(
                      AonwToolbarIconData.production,
                      size: 20,
                      color: AonwColorTokens.brandLight,
                    ),
                  ),
                ),
            if (returnButton == null) SizedBox(width: compact ? 9 : 12),
            Expanded(child: _caption(context, compact)),
            if (onClose != null) _close(context),
          ],
        ),
      );
    },
  );

  Widget _caption(BuildContext context, bool compact) {
    final copy = ProductionCopy.of(context);
    final current = state.options?.currentOption;
    final info = [
      if (current == null)
        context.aonwL10n.cityText('production').toUpperCase()
      else
        copy.rate(current.forecast.productionPerTurn),
      if (treasury case final gold?) copy.treasury(gold),
      if (state.options?.productionOverflow case final amount? when amount > 0)
        '${copy.text(ProductionText.overflow)}: $amount',
    ];
    final resources = state.resources?.output;
    final value = resources == null || resources.isEmpty
        ? '—'
        : resources
              .map((row) => '${copy.resource(row.resource)} ${row.amount}')
              .join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AonwModalHeading(
          label: cityName ?? copy.text(ProductionText.title),
          accent: AonwColorTokens.brand,
        ),
        Wrap(
          spacing: 8,
          children: [for (final item in info) _line(item, compact)],
        ),
        if (resources != null)
          _line('${copy.text(ProductionText.resources)}: $value', compact),
      ],
    );
  }

  Widget _line(String text, bool compact) => Tooltip(
    message: text,
    child: Text(
      text,
      style: AonwTextStyles.bodySmall.copyWith(
        color: AonwColorTokens.textMuted,
        fontSize: compact ? 11 : 12,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );

  Widget _close(BuildContext context) => IconButton(
    key: const ValueKey('close-production'),
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    onPressed: state.commandPending ? null : onClose,
    style: IconButton.styleFrom(
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
    ),
    icon: const AonwToolbarIcon(
      AonwToolbarIconData.close,
      size: 20,
      color: AonwColorTokens.textMuted,
    ),
  );
}
