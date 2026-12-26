import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import 'map_bottom_dock.dart';

typedef MapSelectionContextAction = ({String label, VoidCallback onTap});

/// Compact inspection shortcuts beside the selected unit or hex summary.
final class MapSelectionContextTokens extends StatelessWidget {
  const MapSelectionContextTokens({
    required this.actions,
    required this.fullHud,
    super.key,
  });

  final List<MapSelectionContextAction> actions;
  final bool fullHud;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    final height =
        MediaQuery.textScalerOf(context).scale(12).clamp(12.0, 24.0) + 32;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, action) in actions.indexed) ...[
          if (index > 0)
            if (MapBottomDockLayout.of(context)?.card == true)
              const SizedBox(
                height: 18,
                child: VerticalDivider(color: AonwMapStyle.line, width: 6),
              )
            else
              const SizedBox(width: 6),
          Flexible(
            child: _ContextToken(
              key: ValueKey(('map-selection-context-token', index)),
              icon: actions.length == 2 && index == 1
                  ? Icons.terrain_outlined
                  : Icons.info_outline,
              label: action.label,
              height: height,
              fullHud: fullHud,
              onTap: action.onTap,
            ),
          ),
        ],
      ],
    );
  }
}

final class _ContextToken extends StatelessWidget {
  const _ContextToken({
    required this.label,
    required this.icon,
    required this.height,
    required this.onTap,
    required this.fullHud,
    super.key,
  });

  final String label;
  final IconData icon;
  final double height;
  final VoidCallback onTap;
  final bool fullHud;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Material(
        color: fullHud
            ? Colors.transparent
            : AonwColorTokens.surface.withAlpha(96),
        shape: fullHud ? null : _shape,
        child: InkWell(
          onTap: onTap,
          excludeFromSemantics: true,
          customBorder: _shape,
          child: MapBottomDockLayout.of(context)?.card == true
              ? Container(
                  alignment: Alignment.center,
                  constraints: const BoxConstraints(minWidth: 44),
                  height: height,
                  child: LayoutBuilder(builder: _shortcut),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 44),
                    height: height - 14,
                    decoration: fullHud ? _decoration : null,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label, maxLines: 1, style: _style),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    ),
  );

  Widget _shortcut(BuildContext context, BoxConstraints constraints) {
    final style = AonwTextStyles.commandLabel.copyWith(
      color: AonwMapStyle.muted,
    );
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final fits = painter.width <= constraints.maxWidth;
    painter.dispose();
    return fits
        ? Text(label, style: style)
        : Icon(icon, size: 22, color: AonwMapStyle.muted);
  }

  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AonwRadii.pill),
    side: BorderSide(color: AonwColorTokens.textSecondary.withAlpha(110)),
  );

  static final _decoration = BoxDecoration(
    color: AonwColorTokens.surface.withAlpha(96),
    borderRadius: _shape.borderRadius,
    border: Border.fromBorderSide(_shape.side),
  );

  static const _style = TextStyle(
    color: AonwColorTokens.textSecondary,
    fontFamily: AonwTypography.bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    fontFeatures: AonwTypography.tabularFigures,
  );
}
