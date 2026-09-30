part of 'map_selection_overlay.dart';

extension _MapSelectionCompactArmy on _MapSelectionPanel {
  bool _useCompactArmy(BuildContext context) =>
      unitPanelView == _UnitPanelView.army &&
      unit != null &&
      MapBottomDockLayout.isShortLandscape(context) &&
      MediaQuery.textScalerOf(context).scale(13) > 19.5;

  Widget _compactArmy(BuildContext context) => Column(
    key: const ValueKey('map-selection-panel'),
    mainAxisSize: MainAxisSize.min,
    children: [
      _compactArmyHeader(context),
      const SizedBox(height: AonwSpacing.xs),
      Flexible(child: _compactArmyRows()),
      const SizedBox(height: AonwSpacing.xs),
      ?_toolbar(context),
    ],
  );

  Widget _compactArmyHeader(BuildContext context) {
    final l10n = context.aonwL10n;
    final name = unit!.name.isEmpty
        ? l10n.presentationName(unit!.kind.name)
        : unit!.name;
    final title = '${l10n.armyTitle} · $name';
    return AonwHudSurface(
      key: const ValueKey('army-compact-header'),
      elevation: AonwHudElevation.flat,
      padding: const EdgeInsets.fromLTRB(10, 0, 4, 0),
      child: Row(
        children: [
          Expanded(
            child: Tooltip(
              message: title,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AonwTextStyles.bodyStrong.copyWith(
                  color: AonwColorTokens.brandLight,
                ),
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('close-army-detail'),
            tooltip: l10n.armyClose,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: onCloseArmyDetail,
            icon: const Icon(Icons.close, color: AonwColorTokens.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _compactArmyRows() => AonwHudSurface(
    elevation: AonwHudElevation.flat,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    child: KeyedSubtree(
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
