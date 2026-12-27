import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import 'resource_icon.dart';
import 'resource_pill.dart';
import 'resource_popup.dart';

final class ResourceBar extends StatelessWidget {
  const ResourceBar({
    required this.menu,
    required this.counters,
    required this.onDismiss,
    super.key,
  });
  final Widget? menu;
  final Widget counters;
  final VoidCallback? onDismiss;

  static const _fontSize = 14.0;
  static const _radius = BorderRadius.all(Radius.circular(8));

  // Keep the entire row touchable even when the visible surface is slimmer.
  static EdgeInsets _inset(BuildContext context) => EdgeInsets.symmetric(
    vertical: MediaQuery.textScalerOf(context).scale(_fontSize) > 20 ? 0 : 4,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('map-resource-bar'),
      width: 488,
      height: AonwSizes.minimumInteractive,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: _inset(context),
            child: DecoratedBox(
              key: const ValueKey('map-resource-surface'),
              decoration: BoxDecoration(
                color: AonwMapStyle.hudSurface(context),
                border: Border.fromBorderSide(AonwMapStyle.hudEdge(context)),
                borderRadius: _radius,
              ),
            ),
          ),
          Row(
            children: [
              if (menu case final button?) ...[
                SizedBox.square(
                  dimension: AonwSizes.minimumInteractive,
                  child: onDismiss == null
                      ? button
                      : GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onDismiss,
                          child: ExcludeFocus(
                            child: IgnorePointer(child: button),
                          ),
                        ),
                ),
                const ResourceBarDivider(),
              ],
              Expanded(child: counters),
            ],
          ),
        ],
      ),
    );
  }
}

final class ResourceBarDivider extends StatelessWidget {
  const ResourceBarDivider({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    // Paint on the boundary without taking width away from either target.
    width: 0,
    height: 18,
    child: OverflowBox(
      minWidth: 1,
      maxWidth: 1,
      child: ColoredBox(
        color: AonwMapStyle.muted.withAlpha(
          MediaQuery.highContrastOf(context) ? 180 : 68,
        ),
      ),
    ),
  );
}

final class ResourceBarCounter extends StatelessWidget {
  const ResourceBarCounter({
    required this.kind,
    required this.value,
    required this.color,
    required this.active,
    required this.onPressed,
    required this.warning,
    required this.delta,
    super.key,
  });
  final ResourcePopup kind;
  final String value;
  final Color color;
  final bool active;
  final VoidCallback? onPressed;
  final int? delta;
  final String? warning;

  bool get _turn => kind == ResourcePopup.turn;
  bool get _warn => warning?.isNotEmpty == true;

  @override
  Widget build(BuildContext context) {
    final text = context.aonwL10n;
    final description = [
      '${text.resourceText(kind.name)}: $value',
      if (delta case final income?)
        '${text.resourceText('netPerTurn')}: ${signedResourceAmount(income)}',
      if (_turn) ...[
        text.resourceText('resources'),
        text.resourceText('victory'),
      ],
      if (_warn) warning!,
    ].join(', ');
    return Semantics(
      button: true,
      selected: active,
      label: description,
      child: Tooltip(
        message: description,
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: ResourceBar._radius,
            onTap: onPressed,
            child: Padding(
              padding: ResourceBar._inset(context),
              child: Builder(builder: _surface),
            ),
          ),
        ),
      ),
    );
  }

  Widget _surface(BuildContext context) {
    final edge = Focus.of(context).hasFocus
        ? AonwMapStyle.focusEdge
        : active
        ? const BorderSide(color: AonwMapStyle.gold)
        : BorderSide.none;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.fromBorderSide(edge),
        borderRadius: ResourceBar._radius,
      ),
      child: Ink(
        decoration: BoxDecoration(
          color: active ? AonwMapStyle.subtle : Colors.transparent,
          borderRadius: ResourceBar._radius,
        ),
        child: ExcludeSemantics(child: LayoutBuilder(builder: _content)),
      ),
    );
  }

  Widget _content(BuildContext context, BoxConstraints size) {
    final scale = MediaQuery.textScalerOf(context).scale(ResourceBar._fontSize);
    final amount = _turn
        ? (size.maxWidth < 64 ? value : _turnLabel(context))
        : _amount(context);
    final stacked = amount.length * scale * 0.6 + 20 > size.maxWidth;
    final number = Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          amount,
          maxLines: 1,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: _turn
                ? AonwColorTokens.brandLight
                : AonwColorTokens.textBright,
            fontSize: ResourceBar._fontSize,
            fontFeatures: AonwTypography.tabularFigures,
            height: 1.05,
          ),
        ),
      ),
    );
    return Center(
      child: Flex(
        mainAxisSize: MainAxisSize.min,
        direction: stacked ? Axis.vertical : Axis.horizontal,
        spacing: stacked ? 1 : 4,
        children: [if (!_turn) _icon(16), number, if (_turn) _icon(16)],
      ),
    );
  }

  String _turnLabel(BuildContext context) {
    final title = context.aonwL10n.turnSummary('label', int.parse(value), 0, 0);
    return title[0] + title.substring(1).toLowerCase();
  }

  String _amount(BuildContext context) {
    if (value.length < 5) return value;
    final fmt = NumberFormat.compact(locale: context.aonwL10n.localeName);
    return '${value.startsWith('+') ? '+' : ''}${fmt.format(int.parse(value))}';
  }

  Widget _icon(double size) {
    if (_warn) {
      return Icon(
        Icons.warning_amber_rounded,
        color: AonwColorTokens.warning,
        size: size,
      );
    }
    if (_turn) {
      return AonwToolbarIcon(
        active
            ? AonwToolbarIconData.chevronUp
            : AonwToolbarIconData.chevronDown,
        color: AonwMapStyle.muted,
        size: size,
      );
    }
    return ResourceIcon(
      kind: kind,
      size: size,
      color: color == AonwColorTokens.danger
          ? AonwColorTokens.dangerLight
          : color,
    );
  }
}
