import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../application/unit_logistics_state.dart';

final class MerchantDestinationRow extends StatelessWidget {
  const MerchantDestinationRow({
    required this.name,
    required this.mode,
    required this.cost,
    required this.eta,
    required this.onPressed,
    this.compact = false,
    super.key,
  });

  final String name;
  final MerchantSelectionMode mode;
  final String cost;
  final String eta;
  final VoidCallback? onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: '$name · $cost · $eta',
    child: Semantics(
      button: true,
      enabled: onPressed != null,
      label: '$name · $cost · $eta',
      onTap: onPressed,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AonwColorTokens.chipSurface.withAlpha(200),
            borderRadius: BorderRadius.circular(AonwRadii.button),
            border: Border.all(color: AonwColorTokens.brand.withAlpha(150)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              canRequestFocus: onPressed != null,
              onFocusChange: (focused) {
                if (focused) {
                  unawaited(
                    Scrollable.ensureVisible(
                      context,
                      alignment: 0.5,
                      duration: AonwMotion.snap,
                    ),
                  );
                }
              },
              borderRadius: BorderRadius.circular(AonwRadii.button),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: compact ? 0 : 10,
                  ),
                  child: Row(
                    children: [
                      AonwToolbarIcon(
                        mode == MerchantSelectionMode.tradeRoute
                            ? AonwToolbarIconData.commerce
                            : AonwToolbarIconData.city,
                        color: AonwColorTokens.brand,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: _labels()),
                      if (compact) ...[
                        const SizedBox(width: 8),
                        Text('$cost · $eta', style: AonwTextStyles.cardMeta),
                      ],
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: AonwColorTokens.brand,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _labels() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AonwTextStyles.bodyStrong.copyWith(
          color: AonwColorTokens.brandLight,
        ),
      ),
      if (!compact) ...[
        const SizedBox(height: 2),
        Text('$cost · $eta', style: AonwTextStyles.cardMeta),
      ],
    ],
  );
}
