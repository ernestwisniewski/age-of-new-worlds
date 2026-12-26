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

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('map-resource-bar'),
    height: 50,
    constraints: const BoxConstraints(maxWidth: 600),
    decoration: BoxDecoration(
      color: AonwMapStyle.surface,
      borderRadius: BorderRadius.circular(12),
    ),
    foregroundDecoration: BoxDecoration(
      border: Border.all(color: AonwMapStyle.line),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        if (menu case final button?) ...[
          SizedBox.square(
            dimension: 50,
            child: onDismiss == null
                ? button
                : GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onDismiss,
                    child: ExcludeFocus(child: IgnorePointer(child: button)),
                  ),
          ),
          const ResourceBarDivider(),
        ],
        Expanded(child: counters),
      ],
    ),
  );
}

final class ResourceBarDivider extends StatelessWidget {
  const ResourceBarDivider({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 24,
    child: VerticalDivider(width: 8, thickness: 1, color: AonwMapStyle.line),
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
          color: active ? AonwMapStyle.subtle : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onPressed,
            child: ExcludeSemantics(child: LayoutBuilder(builder: _content)),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BoxConstraints size) {
    final scale = MediaQuery.textScalerOf(context).scale(16);
    final stacked =
        !_turn &&
        (scale > 21 || value.length * scale * 0.6 + 26 > size.maxWidth);
    final amount = _turn ? _turnLabel(context) : _amount(context);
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
            fontSize: 16,
            height: 1.05,
          ),
        ),
      ),
    );
    return Center(
      child: Flex(
        mainAxisSize: MainAxisSize.min,
        direction: stacked ? Axis.vertical : Axis.horizontal,
        spacing: stacked ? 1 : 5,
        children: [
          if (!_turn) _icon(stacked ? 16 : 20),
          number,
          if (_turn) _icon(16),
        ],
      ),
    );
  }

  String _turnLabel(BuildContext context) {
    final title = context.aonwL10n.turnSummary('label', int.parse(value), 0, 0);
    return title[0] + title.substring(1).toLowerCase();
  }

  String _amount(BuildContext context) {
    if (value.length < 5) return value;
    final fmt = NumberFormat.compact(
      locale: Localizations.localeOf(context).languageCode,
    );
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
    return ResourceIcon(kind: kind, size: size, color: color);
  }
}
