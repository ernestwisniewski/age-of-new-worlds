part of 'map_selection_section.dart';

/// The card owns its padding. Compact rows remain independently tappable.
final class _SelectionContextSurface extends StatelessWidget {
  const _SelectionContextSurface({
    required this.child,
    this.trailing,
    this.compactCommand,
    this.compactToggle,
  });

  final Widget child;
  final Widget? trailing;
  final Widget? compactCommand;
  final Widget? compactToggle;

  @override
  Widget build(BuildContext context) {
    if (MapBottomDockLayout.of(context)?.card == true) {
      return Row(
        key: const ValueKey('map-selection-context'),
        children: [
          Expanded(child: child),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      );
    }
    final framed = AonwHudFrame.reservesMenu(context);
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        key: const ValueKey('map-selection-context'),
        decoration: framed
            ? MapBottomDockLayout.cardDecoration(context)
            : _decoration(),
        child: Padding(
          padding: _padding(framed),
          child: Row(
            mainAxisSize: compactCommand == null
                ? MainAxisSize.min
                : MainAxisSize.max,
            children: [
              if (compactCommand == null)
                Flexible(child: child)
              else
                Expanded(child: child),
              if (trailing case final action?) ...[
                const SizedBox(width: 6),
                action,
              ],
              if (compactCommand case final command?) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 186),
                  child: command,
                ),
              ],
              if (compactToggle case final toggle?) ...[
                const SizedBox(width: 6),
                toggle,
              ],
            ],
          ),
        ),
      ),
    );
  }

  EdgeInsets _padding(bool framed) {
    if (compactCommand == null) {
      return const EdgeInsets.symmetric(horizontal: 10);
    }
    final vertical = framed ? 4.0 : 6.0;
    return EdgeInsets.fromLTRB(8, vertical, 6, vertical);
  }

  BoxDecoration _decoration() => BoxDecoration(
    color: AonwColorTokens.surface.withAlpha(
      compactCommand == null ? 210 : 222,
    ),
    borderRadius: BorderRadius.circular(compactCommand == null ? 12 : 8),
    border: Border.all(
      color: AonwColorTokens.brand.withAlpha(
        compactCommand == null ? 110 : 145,
      ),
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withAlpha(compactCommand == null ? 80 : 115),
        blurRadius: compactCommand == null ? 12 : 20,
        offset: Offset(0, compactCommand == null ? 4 : 6),
      ),
      if (compactCommand != null)
        BoxShadow(color: AonwColorTokens.brand.withAlpha(42), blurRadius: 20),
    ],
  );
}

final class _SelectionContextLine extends StatelessWidget {
  const _SelectionContextLine({
    required this.title,
    required this.subtitle,
    required this.orderStatus,
    required this.leading,
    required this.expanded,
    required this.compact,
    required this.onToggle,
    required this.contextActions,
  });

  final String title;
  final String subtitle;
  final String? orderStatus;
  final Widget? leading;
  final bool? expanded;
  final bool compact;
  final VoidCallback onToggle;
  final List<MapSelectionContextAction> contextActions;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final extent = 42 + ((scale - 1) * 18).clamp(0.0, 14.0);
    if (AonwHudFrame.reservesMenu(context)) {
      return LayoutBuilder(
        builder: (context, bounds) =>
            _header(context, bounds.maxWidth, extent - 4),
      );
    }
    return _toggle(
      Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 2 : 7),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: extent),
          child: _legacyLayout(context, extent),
        ),
      ),
    );
  }

  Widget _toggle(Widget child) => Tooltip(
    message: [
      title,
      if (subtitle.isNotEmpty) subtitle,
      ?orderStatus,
    ].join('\n'),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: const ValueKey('toggle-selection-details'),
        onTap: onToggle,
        borderRadius: BorderRadius.circular(AonwRadii.button),
        child: Semantics(button: true, expanded: expanded, child: child),
      ),
    ),
  );

  Widget _header(BuildContext context, double width, double extent) {
    final card = MapBottomDockLayout.of(context)?.card == true;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final summary = _summary(
      extent,
      card: card,
      wrapTitle: card && scale <= 1.25,
    );
    if (contextActions.isEmpty) return summary;
    final minimum = MapSelectionContextTokens.minimumWidth(
      contextActions.length,
    );
    final stacked = _stackShortcuts(card, width, minimum, scale);
    final labelled = stacked || (contextActions.length == 1 && width >= 240);
    final shortcuts = MapSelectionContextTokens(
      actions: contextActions,
      fullHud: true,
      showLabels: labelled,
    );
    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [summary, shortcuts],
      );
    }
    return Row(
      spacing: 8,
      children: [
        Expanded(child: summary),
        SizedBox(
          width: labelled ? (width * .45).clamp(minimum, 190) : minimum,
          child: shortcuts,
        ),
      ],
    );
  }

  // Keep the command inline in short windows. A card can put both shortcuts
  // below the title to leave room for enlarged text.
  bool _stackShortcuts(bool card, double width, double minimum, double scale) =>
      (card && width < 264 * scale) ||
      (compact && orderStatus != null && width < minimum + 160 * scale) ||
      (expanded == null && width < 240) ||
      width < minimum + AonwSizes.minimumInteractive + 8;

  Widget _summary(
    double extent, {
    required bool card,
    required bool wrapTitle,
  }) => _toggle(
    ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AonwSizes.minimumInteractive,
      ),
      child: LayoutBuilder(
        builder: (context, bounds) => Row(
          children: [
            if (_showPortrait(context, bounds.maxWidth, extent, card)) ...[
              SizedBox.square(dimension: extent, child: leading),
              const SizedBox(width: 8),
            ],
            Expanded(child: _summaryText(card, wrapTitle)),
          ],
        ),
      ),
    ),
  );

  bool _showPortrait(
    BuildContext context,
    double width,
    double extent,
    bool card,
  ) {
    if (leading == null) return false;
    // Prioritize the unit name beside the side rail at large text sizes.
    if (card &&
        expanded == true &&
        width < MediaQuery.textScalerOf(context).scale(14) * 9) {
      return false;
    }
    // Reserve room for two lines on cards and a single line in landscape.
    final minimum = orderStatus == null
        ? 60.0
        : MediaQuery.textScalerOf(context).scale(14) * (card ? 9 : 12) + 10;
    return width >= extent + minimum;
  }

  Widget _heading(bool card, bool wrapTitle) => Text(
    title,
    key: const ValueKey('map-selection-summary'),
    style: AonwMapStyle.title.copyWith(fontSize: card ? 16 : 15),
    maxLines: wrapTitle ? 2 : 1,
    overflow: TextOverflow.ellipsis,
  );

  Widget _summaryText(bool card, bool wrapTitle) {
    final heading = _heading(card, wrapTitle);
    final status = _statusLabel(card);
    final inline = !card && !compact && status != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (inline)
          Row(
            spacing: 6,
            children: [
              Expanded(child: heading),
              Flexible(flex: 2, child: status),
            ],
          )
        else
          heading,
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            key: const ValueKey('map-selection-subtitle'),
            style: AonwTextStyles.commandLabel.copyWith(
              color: AonwMapStyle.muted,
              fontSize: card ? 14 : 12,
              height: card ? 1.25 : 1.15,
            ),
            maxLines: card ? 2 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        if (!inline) ?status,
      ],
    );
  }

  Widget? _statusLabel(bool card) {
    final status = orderStatus;
    if (status == null) return null;
    final label = Text(
      status,
      key: const ValueKey('map-selection-order-status'),
      style: AonwTextStyles.commandLabel.copyWith(
        color: AonwMapStyle.gold,
        fontSize: 14,
        height: 1.15,
      ),
      maxLines: card ? 2 : 1,
      overflow: TextOverflow.ellipsis,
    );
    return card ? label : FittedBox(fit: BoxFit.scaleDown, child: label);
  }

  Widget _legacyLayout(BuildContext context, double extent) {
    final screen = MediaQuery.sizeOf(context);
    if (contextActions.isNotEmpty &&
        screen.height >= 540 &&
        screen.width < 600 &&
        MediaQuery.textScalerOf(context).scale(12) >= 18) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _content(extent, inline: false),
          MapSelectionContextTokens(actions: contextActions, fullHud: false),
        ],
      );
    }
    return _content(extent);
  }

  Widget _content(double extent, {bool inline = true}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (leading case final sprite?) ...[
        SizedBox.square(
          dimension: extent,
          child: Center(child: sprite),
        ),
        const SizedBox(width: 8),
      ],
      Flexible(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label(
                title,
                'map-selection-summary',
                14,
                AonwColorTokens.textPrimary,
              ),
              if (subtitle.isNotEmpty)
                _label(
                  subtitle,
                  'map-selection-subtitle',
                  12,
                  AonwColorTokens.textSecondary,
                ),
            ],
          ),
        ),
      ),
      if (inline && contextActions.isNotEmpty) ...[
        const SizedBox(width: 16),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: MapSelectionContextTokens(
              actions: contextActions,
              fullHud: false,
            ),
          ),
        ),
      ],
    ],
  );

  Widget _label(String value, String key, double size, Color color) => Text(
    value,
    key: ValueKey(key),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AonwTextStyles.chipLabel.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.15,
    ),
  );
}
