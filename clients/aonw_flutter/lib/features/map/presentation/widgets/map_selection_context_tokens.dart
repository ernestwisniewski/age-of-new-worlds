import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_toolbar_icon.dart';

typedef MapSelectionContextAction = ({
  String label,
  AonwToolbarIconData icon,
  VoidCallback onTap,
});

/// Inspection controls are independent of the action on the selection title.
final class MapSelectionContextTokens extends StatelessWidget {
  const MapSelectionContextTokens({
    required this.actions,
    required this.fullHud,
    this.showLabels = false,
    super.key,
  });

  final List<MapSelectionContextAction> actions;
  final bool fullHud;
  final bool showLabels;

  static const _gap = 6.0;
  static double minimumWidth(int count) =>
      count * AonwSizes.minimumInteractive + (count - 1) * _gap;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        for (final (index, action) in actions.indexed)
          Flexible(
            fit: fullHud ? FlexFit.tight : FlexFit.loose,
            child: _ContextToken(
              key: ValueKey(('map-selection-context-token', index)),
              action: action,
              fullHud: fullHud,
              showLabel: showLabels,
            ),
          ),
      ],
    );
  }
}

final class _ContextToken extends StatelessWidget {
  const _ContextToken({
    required this.action,
    required this.fullHud,
    required this.showLabel,
    super.key,
  });

  final MapSelectionContextAction action;
  final bool fullHud;
  final bool showLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: true,
    label: action.label,
    onTap: action.onTap,
    excludeSemantics: true,
    child: Tooltip(
      message: action.label,
      excludeFromSemantics: true,
      child: Material(
        color: fullHud
            ? AonwMapStyle.subtle
            : AonwColorTokens.surface.withAlpha(96),
        shape: fullHud ? _shortcutShape : _pill,
        child: InkWell(
          onTap: action.onTap,
          excludeFromSemantics: true,
          customBorder: fullHud ? _shortcutShape : _pill,
          child: fullHud ? _shortcut() : _legacyLabel(context),
        ),
      ),
    ),
  );

  Widget _shortcut() => SizedBox(
    height: AonwSizes.minimumInteractive,
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AonwToolbarIcon(action.icon, color: AonwMapStyle.muted, size: 21),
          if (showLabel)
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(left: 6, right: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    action.label,
                    maxLines: 1,
                    style: AonwTextStyles.commandLabel.copyWith(
                      color: AonwMapStyle.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _legacyLabel(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Container(
      constraints: const BoxConstraints(minWidth: 44),
      height: MediaQuery.textScalerOf(context).scale(12).clamp(12.0, 24.0) + 18,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(action.label, maxLines: 1, style: _style),
        ),
      ),
    ),
  );

  static final _shortcutShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AonwRadii.panel),
    side: const BorderSide(color: AonwMapStyle.line),
  );

  static final _pill = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AonwRadii.pill),
    side: BorderSide(color: AonwColorTokens.textSecondary.withAlpha(110)),
  );

  static const _style = TextStyle(
    color: AonwColorTokens.textSecondary,
    fontFamily: AonwTypography.bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    fontFeatures: AonwTypography.tabularFigures,
  );
}
