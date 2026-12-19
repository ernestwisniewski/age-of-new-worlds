import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import 'resource_icon.dart';
import 'resource_popup.dart';

final class ResourcePill extends StatelessWidget {
  const ResourcePill({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.active,
    required this.onPressed,
    this.delta,
    this.warning,
    super.key,
  });

  final String label;
  final String value;
  final int? delta;
  final String? warning;
  final ResourcePopup icon;
  final Color color;
  final bool active;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 520;
    final besideMenu = AonwHudFrame.reservesMenu(context);
    final accent = besideMenu && warning == null
        ? switch (icon) {
            ResourcePopup.gold || ResourcePopup.turn => AonwColorTokens.brand,
            ResourcePopup.victory => AonwColorTokens.info,
            _ => color,
          }
        : color;
    final description =
        '$label: $value${delta == null ? '' : ' (${signedResourceAmount(delta!)})'}'
        '${warning == null ? '' : '\n$warning'}';
    return Semantics(
      button: true,
      selected: active,
      label: description,
      child: Tooltip(
        message: description,
        excludeFromSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: onPressed,
            onLongPress: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: _surface(
                  compact,
                  accent,
                  besideMenu,
                  size.height >= size.width,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _surface(bool compact, Color accent, bool besideMenu, bool portrait) {
    final victory = besideMenu && icon == ResourcePopup.victory;
    final foreground = active ? AonwColorTokens.background : accent;
    return Container(
      constraints: BoxConstraints(
        minHeight: 34,
        maxWidth: !victory
            ? double.infinity
            : portrait
            ? 54
            : compact
            ? 132
            : 190,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: besideMenu ? 0 : 7,
      ),
      decoration: _decoration(besideMenu, accent),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (warning != null) ...[
              Icon(Icons.warning_amber_rounded, size: 16, color: foreground),
              const SizedBox(width: 4),
            ],
            if (_showIcon(besideMenu, portrait)) ...[
              _icon(besideMenu, compact ? 12 : 16, foreground),
              SizedBox(
                width: besideMenu && compact
                    ? 4
                    : victory
                    ? 6
                    : 5,
              ),
            ],
            if (victory)
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: _numberStyle(foreground, compact, besideMenu),
                ),
              )
            else
              Text(
                _displayValue(besideMenu),
                style: _numberStyle(foreground, compact, besideMenu),
              ),
            if (_displayDelta(besideMenu) case final change?) ...[
              SizedBox(width: besideMenu ? 4 : 5),
              _income(change, foreground, besideMenu),
            ],
          ],
        ),
      ),
    );
  }

  Widget _icon(bool besideMenu, double size, Color foreground) {
    final path = switch (icon) {
      ResourcePopup.victory => AonwToolbarIconData.stats,
      ResourcePopup.stability => AonwToolbarIconData.defense,
      ResourcePopup.resources => AonwToolbarIconData.resources,
      ResourcePopup.science => AonwToolbarIconData.science,
      _ => null,
    };
    if (besideMenu && path != null) {
      return AonwToolbarIcon(path, color: foreground, size: size);
    }
    return ResourceIcon(kind: icon, size: size, color: foreground);
  }

  TextStyle _numberStyle(Color foreground, bool compact, bool besideMenu) {
    final style = TextStyle(
      color: foreground,
      fontWeight: FontWeight.w700,
      fontFeatures: AonwTypography.tabularFigures,
    );
    if (!besideMenu) return style;
    return style.copyWith(
      color: active ? foreground : AonwColorTokens.brandLight,
      fontFamily: AonwTypography.bodyFamily,
      fontSize: compact ? 10.5 : 11,
      letterSpacing: 0,
      shadows: const [
        Shadow(color: Color(0x80000000), blurRadius: 1, offset: Offset(0, 1)),
      ],
    );
  }

  String _displayValue(bool besideMenu) =>
      besideMenu && icon == ResourcePopup.turn ? 'T$value' : value;

  int? _displayDelta(bool besideMenu) =>
      besideMenu && delta == 0 ? null : delta;

  Widget _income(int change, Color foreground, bool besideMenu) {
    final amount = signedResourceAmount(change);
    if (!besideMenu) {
      return Text(amount, style: TextStyle(color: foreground, fontSize: 11));
    }
    final positive = change > 0;
    final color = positive ? AonwColorTokens.success : AonwColorTokens.danger;
    return Text(
      positive ? '▲ $amount' : '▼ $amount',
      maxLines: 1,
      softWrap: false,
      style: _numberStyle(
        foreground,
        true,
        true,
      ).copyWith(color: active ? foreground : color),
    );
  }

  bool _showIcon(bool besideMenu, bool portrait) =>
      !besideMenu ||
      (icon != ResourcePopup.turn &&
          (!portrait || icon != ResourcePopup.victory));

  BoxDecoration _decoration(bool besideMenu, Color accent) => BoxDecoration(
    boxShadow: besideMenu
        ? const [
            BoxShadow(
              color: Color(0x5C000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ]
        : null,
    color: active
        ? accent.withAlpha(230)
        : besideMenu
        ? AonwColorTokens.background.withAlpha(215)
        : AonwColorTokens.surface.withAlpha(235),
    borderRadius: BorderRadius.circular(99),
    border: Border.all(
      color: active
          ? AonwColorTokens.brandLight
          : accent.withAlpha(besideMenu ? 110 : 170),
      width: besideMenu && active ? 1.4 : 1,
    ),
  );
}

String signedResourceAmount(int value) => value > 0 ? '+$value' : '$value';
