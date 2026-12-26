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
    return Align(
      widthFactor: 1,
      heightFactor: 1,
      child: DecoratedBox(
        key: const ValueKey('map-selection-context'),
        decoration: _decoration(),
        child: Padding(
          padding: compactCommand == null
              ? const EdgeInsets.symmetric(horizontal: 10)
              : const EdgeInsets.fromLTRB(8, 6, 6, 6),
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
    required this.leading,
    required this.expanded,
    required this.compact,
    required this.onToggle,
    required this.contextActions,
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final bool? expanded;
  final bool compact;
  final VoidCallback onToggle;
  final List<MapSelectionContextAction> contextActions;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final extent = 42 + ((scale - 1) * 18).clamp(0.0, 14.0);
    final fullHud =
        AonwHudFrame.reservesMenu(context) && !compact && scale <= 1.5;
    return Tooltip(
      message: [title, if (subtitle.isNotEmpty) subtitle].join('\n'),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('toggle-selection-details'),
          onTap: onToggle,
          borderRadius: BorderRadius.circular(AonwRadii.button),
          child: Semantics(
            button: true,
            expanded: expanded,
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: compact
                    ? 2
                    : fullHud
                    ? 3
                    : 7,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: extent),
                child: _layout(context, extent, fullHud),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, double extent, bool fullHud) {
    final screen = MediaQuery.sizeOf(context);
    if (MapBottomDockLayout.of(context)?.card == true) {
      return _cardLine(context, extent);
    }
    if (contextActions.isNotEmpty &&
        screen.height >= 540 &&
        screen.width < 600 &&
        MediaQuery.textScalerOf(context).scale(12) >= 18) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _content(extent, fullHud, inline: false),
          MapSelectionContextTokens(actions: contextActions, fullHud: fullHud),
        ],
      );
    }
    // At large sizes the turn command has its own row. Use that space for
    // the unit's health and movement instead of splitting it equally.
    final wideSummary =
        !compact &&
        MapBottomDockLayout.isShortLandscape(context) &&
        AonwHudFrame.reservesMenu(context);
    return _content(extent, fullHud, summaryFlex: wideSummary ? 2 : 1);
  }

  Widget _cardLine(BuildContext context, double extent) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final shortcuts = MapSelectionContextTokens(
        actions: contextActions,
        fullHud: true,
      );
      final stacked =
          contextActions.isNotEmpty && constraints.maxWidth < 264 * scale;
      final summary = Row(
        children: [
          if (leading case final portrait?) ...[
            SizedBox.square(dimension: extent, child: portrait),
            const SizedBox(width: 10),
          ],
          _cardTitle(),
          if (!stacked && contextActions.isNotEmpty) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: contextActions.length == 1
                    ? constraints.maxWidth * 0.45
                    : (constraints.maxWidth * 0.33).clamp(94, 168),
              ),
              child: shortcuts,
            ),
          ],
        ],
      );
      if (!stacked) return summary;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [summary, shortcuts],
      );
    },
  );

  Widget _cardTitle() => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          key: const ValueKey('map-selection-summary'),
          style: AonwMapStyle.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            key: const ValueKey('map-selection-subtitle'),
            style: AonwTextStyles.commandLabel.copyWith(
              color: AonwMapStyle.muted,
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    ),
  );

  Widget _content(
    double extent,
    bool fullHud, {
    bool inline = true,
    int summaryFlex = 1,
  }) => Row(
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
        flex: summaryFlex,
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
                fullHud,
              ),
              if (subtitle.isNotEmpty)
                _label(
                  subtitle,
                  'map-selection-subtitle',
                  12,
                  AonwColorTokens.textSecondary,
                  fullHud,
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
              fullHud: fullHud,
            ),
          ),
        ),
      ],
    ],
  );

  Widget _label(
    String value,
    String key,
    double size,
    Color color,
    bool fullHud,
  ) => Text(
    value,
    key: ValueKey(key),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AonwTextStyles.chipLabel.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: color,
      height: fullHud ? 20 / 14 : 1.15,
    ),
  );
}
