import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';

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
    final textScale = MediaQuery.textScalerOf(context).scale(10.5) / 10.5;
    final height = 24.0 * textScale.clamp(1.0, 2.0);
    return SingleChildScrollView(
      key: const ValueKey('map-selection-context-token-scroll'),
      scrollDirection: Axis.horizontal,
      reverse: true,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, action) in actions.indexed) ...[
            if (index > 0) const SizedBox(width: 6),
            _ContextToken(
              key: ValueKey(('map-selection-context-token', index)),
              label: action.label,
              height: height,
              fullHud: fullHud,
              onTap: action.onTap,
            ),
          ],
        ],
      ),
    );
  }
}

final class _ContextToken extends StatelessWidget {
  const _ContextToken({
    required this.label,
    required this.height,
    required this.onTap,
    required this.fullHud,
    super.key,
  });

  final String label;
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
          child: Container(
            height: height,
            decoration: fullHud ? _decoration : null,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(label, maxLines: 1, style: _style),
          ),
        ),
      ),
    ),
  );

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
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    fontFeatures: AonwTypography.tabularFigures,
  );
}
