part of 'map_selection_overlay.dart';

extension _MapSelectionCompactArmy on _MapSelectionPanel {
  bool _useCompactArmy(BuildContext context) =>
      unitPanelView == _UnitPanelView.army &&
      unit != null &&
      MapBottomDockLayout.isShortLandscape(context) &&
      MediaQuery.textScalerOf(context).scale(13) > 19.5;

  Widget _compactArmy(BuildContext context) {
    final l10n = context.aonwL10n;
    final name = unit!.name.isEmpty
        ? l10n.presentationName(unit!.kind.name)
        : unit!.name;
    final title = '${l10n.armyTitle} · $name';
    const closeKey = ValueKey('close-army-detail');
    return _SelectionList(
      headerKey: const ValueKey('army-compact-header'),
      title: title,
      tooltip: title,
      icon: AonwToolbarIconData.army,
      close: AonwHudFrame.reservesMenu(context)
          ? _selectionListClose(closeKey, l10n.armyClose, onCloseArmyDetail)
          : IconButton(
              key: closeKey,
              tooltip: l10n.armyClose,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: onCloseArmyDetail,
              icon: const Icon(Icons.close, color: AonwColorTokens.textMuted),
            ),
      footer: _toolbar(context),
      rows: KeyedSubtree(
        key: ValueKey(selectionIdentity),
        child: SingleChildScrollView(
          key: const ValueKey('army-detail-scroll'),
          child: ArmyDetailPanel(
            unit: unit!,
            player: player,
            logistics: interaction.unitLogistics,
            enabled:
                _commandsEnabled && interaction.combat?.commandPending != true,
            onDetach: onArmyDetach,
            showHeader: false,
            compactRows: true,
          ),
        ),
      ),
    );
  }
}

/// Army composition and merchant destinations keep the header and actions
/// pinned. Only the list itself consumes vertical scroll gestures.
final class _SelectionList extends StatelessWidget {
  const _SelectionList({
    required this.headerKey,
    required this.title,
    required this.tooltip,
    required this.icon,
    required this.close,
    required this.rows,
    required this.footer,
  });

  final Key headerKey;
  final String title;
  final String tooltip;
  final AonwToolbarIconData icon;
  final Widget close;
  final Widget rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final compact = MapBottomDockLayout.isShortLandscape(context);
    if (!AonwHudFrame.reservesMenu(context)) return _legacy(compact);
    final joined = MapBottomDockLayout.of(context)?.hasFooter == true;
    return DecoratedBox(
      key: const ValueKey('map-selection-panel'),
      decoration: MapBottomDockLayout.cardDecoration(joined: joined),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(10, 0, 10, 4)
              : const EdgeInsets.fromLTRB(14, 8, 14, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _header(live: true, compact: compact),
              const Divider(height: 1, color: AonwMapStyle.line),
              SizedBox(height: compact ? 3 : 8),
              Flexible(child: rows),
              if (footer != null) ...[const SizedBox(height: 4), footer!],
            ],
          ),
        ),
      ),
    );
  }

  Widget _legacy(bool compact) => Column(
    key: const ValueKey('map-selection-panel'),
    mainAxisSize: MainAxisSize.min,
    spacing: AonwSpacing.xs,
    children: [
      AonwHudSurface(
        elevation: AonwHudElevation.flat,
        padding: const EdgeInsets.fromLTRB(10, 0, 4, 0),
        child: _header(live: false, compact: compact),
      ),
      Flexible(
        child: AonwHudSurface(
          elevation: AonwHudElevation.flat,
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: compact ? 4 : 10,
          ),
          child: rows,
        ),
      ),
      ?footer,
    ],
  );

  Widget _header({required bool live, required bool compact}) => Row(
    key: headerKey,
    children: [
      if (live) ...[
        AonwToolbarIcon(icon, color: AonwMapStyle.gold, size: 22),
        const SizedBox(width: 8),
      ],
      Expanded(
        child: Tooltip(
          message: tooltip,
          child: Text(
            title,
            maxLines: !live || compact ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: live
                ? AonwMapStyle.title.copyWith(fontSize: compact ? 15 : 18)
                : AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.brandLight,
                  ),
          ),
        ),
      ),
      close,
    ],
  );
}

Widget _selectionListClose(Key key, String label, VoidCallback? onClose) =>
    IconButton(
      key: key,
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AonwSizes.minimumInteractive),
        foregroundColor: AonwMapStyle.muted,
        backgroundColor: Colors.transparent,
        side: BorderSide.none,
      ),
      onPressed: onClose,
      icon: const Icon(Icons.close),
    );
