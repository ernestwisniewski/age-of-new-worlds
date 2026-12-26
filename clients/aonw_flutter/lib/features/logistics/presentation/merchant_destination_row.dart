import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../application/unit_logistics_state.dart';

final class MerchantDestinationRow extends StatelessWidget {
  const MerchantDestinationRow({
    required this.cityName,
    required this.mode,
    required this.cost,
    required this.eta,
    required this.onPressed,
    this.qualifier,
    this.pending = false,
    this.compact = false,
    super.key,
  });

  final String cityName;
  final String? qualifier;
  final MerchantSelectionMode mode;
  final String cost;
  final String eta;
  final VoidCallback? onPressed;
  final bool pending;
  final bool compact;

  String get name => qualifier == null ? cityName : '$cityName · $qualifier';

  @override
  Widget build(BuildContext context) {
    final label = '$name · $cost · $eta';
    final radius = BorderRadius.circular(AonwRadii.button);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        selected: pending,
        label: label,
        onTap: onPressed,
        excludeSemantics: true,
        child: Material(
          color: pending
              ? AonwColorTokens.chipSurfaceDim
              : AonwColorTokens.chipSurface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: AonwColorTokens.brand.withAlpha(pending ? 255 : 100),
            ),
          ),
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
            borderRadius: radius,
            child: _content(),
          ),
        ),
      ),
    );
  }

  Widget _content() => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: compact ? 0 : 10),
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
          Expanded(child: LayoutBuilder(builder: _details)),
          const SizedBox(width: 4),
          Icon(
            pending ? Icons.hourglass_top : Icons.chevron_right,
            size: 18,
            color: onPressed != null || pending
                ? AonwColorTokens.brand
                : AonwColorTokens.textTertiary,
          ),
        ],
      ),
    ),
  );

  Widget _details(BuildContext context, BoxConstraints bounds) {
    final scale = MediaQuery.textScalerOf(context);
    final inline = bounds.maxWidth >= scale.scale(compact ? 195 : 335);
    final city = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          cityName,
          maxLines: compact ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.brandLight,
          ),
        ),
        // Truncating the name must never hide the distinction between two cities.
        if (qualifier case final label?)
          Text(label, style: AonwTextStyles.cardMeta),
      ],
    );
    final figures = Wrap(
      alignment: inline ? WrapAlignment.end : WrapAlignment.start,
      spacing: 12,
      runSpacing: 4,
      children: [
        _metric(AonwToolbarIconData.move, cost, AonwColorTokens.info),
        _metric(AonwToolbarIconData.hourglass, eta, AonwColorTokens.brand),
      ],
    );
    if (!inline) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [city, figures],
      );
    }
    return Row(
      spacing: 8,
      children: [
        Expanded(child: city),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: bounds.maxWidth * 0.62),
          child: figures,
        ),
      ],
    );
  }

  Widget _metric(AonwToolbarIconData icon, String value, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      AonwToolbarIcon(icon, color: color, size: 15),
      Flexible(
        child: Text(
          value,
          style: AonwTextStyles.cardMeta.copyWith(
            color: AonwColorTokens.textPrimary,
          ),
        ),
      ),
    ],
  );
}
