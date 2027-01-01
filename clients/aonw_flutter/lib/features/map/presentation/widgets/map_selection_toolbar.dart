part of 'map_selection_overlay.dart';

extension _MapSelectionToolbar on _MapSelectionPanel {
  Widget? _toolbar(BuildContext context) {
    if (interaction.attackTargeting != null) {
      if (AonwHudFrame.reservesMenu(context)) return actions?.cancel;
      return MapSelectionActionStrip(
        identity: selectionIdentity,
        groups: [
          if (actions?.cancel case final cancel?) [cancel],
        ],
      );
    }
    if (_decisionOwnsToolbar || _plainTile(context)) return null;
    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: MapSelectionActionStrip(
        identity: selectionIdentity,
        groups: [
          ...unit == null ? _hexGroups(context) : _unitGroups(context),
          if (actions?.cancel case final cancel? when _needsCancel(context))
            [cancel],
        ],
      ),
    );
  }

  // Tapping the active Move button exits targeting before a destination
  // is chosen. A plotted route keeps its own pinned confirmation and cancel.
  bool _needsCancel(BuildContext context) {
    if (interaction.hasExclusiveOrder) return false;
    final canExitWithMove =
        unit != null &&
        !_merchantSupported &&
        interaction.moveTargeting &&
        onToggleMoveTargeting != null;
    return !AonwHudFrame.reservesMenu(context) || !canExitWithMove;
  }

  bool get _decisionOwnsToolbar =>
      actions != null &&
      interaction.attackTargeting == null &&
      [
        interaction.route != null,
        interaction.combat != null,
        interaction.city?.founderUnitId != null,
        interaction.worker?.actionsOpen == true,
      ].contains(true);

  bool get _commandsEnabled => !readOnly && interaction.selectionCommandsReady;

  Widget _inspectAction(BuildContext context) => AonwToolbarButton(
    key: const ValueKey('inspect-selection'),
    tooltip: _stackedTile && AonwHudFrame.reservesMenu(context)
        ? context.aonwL10n.selectionAction('units')
        : context.aonwL10n.hexInspectionText('description'),
    icon: AonwToolbarIconData.info,
    information: true,
    onPressed: onInspect,
  );

  bool get _stackedTile =>
      unit == null &&
      city == null &&
      player.fog.visibilityAt(coordinate) == MapFogVisibilityView.visible &&
      player.unitsAt(coordinate).length >= 2;

  List<Widget> _unitInspectionActions(BuildContext context) => [
    if (!AonwHudFrame.reservesMenu(context)) _inspectAction(context),
    if (MapSupplyControls.maybeOf(context) case final supply?) ...[
      if (supply.recovery case final recovery?)
        AonwToolbarButton(
          key: const ValueKey('preview-supply-recovery'),
          tooltip: _recoveryTooltip(context, recovery),
          label: context.aonwL10n.supplyRecoveryTitle,
          icon: AonwToolbarIconData.route,
          onPressed: supply.onRecover,
        ),
      AonwToolbarButton(
        key: const ValueKey('toggle-supply-map'),
        tooltip: supply.tooltip(context),
        label: context.aonwL10n.supplyMapTitle,
        icon: AonwToolbarIconData.road,
        selected: supply.showing,
        onPressed: supply.onToggle,
      ),
    ],
    if (ArmyDetailPanel.supportsInspection(unit))
      AonwToolbarButton(
        key: const ValueKey('open-army'),
        tooltip: context.aonwL10n.armyTitle,
        icon: AonwToolbarIconData.army,
        selected: unitPanelView == _UnitPanelView.army,
        focusNode: armyFocusNode,
        onPressed: onToggleArmyDetail,
      ),
  ];

  String _recoveryTooltip(BuildContext context, ArmySupplyRecoveryView plan) {
    final l10n = context.aonwL10n;
    final options = interaction.actionDeck!.options!;
    return [
      l10n.supplyRecoveryPreview,
      _recoveryStats(l10n, options, plan),
      l10n.supplyRecoveryHealing(
        options.supply!.recoveryPerTurn,
        plan.recoveryPerTurn,
      ),
    ].join('\n');
  }

  bool _plainTile(BuildContext context) =>
      unit == null &&
      city == null &&
      !_decisionOpen &&
      player.artifactsAt(coordinate).isEmpty &&
      tile != null &&
      AonwHudFrame.reservesMenu(context) &&
      !_stackedTile;

  List<List<Widget>> _hexGroups(BuildContext context) => [
    if (city == null || !AonwHudFrame.reservesMenu(context))
      [_inspectAction(context)],
    if (AonwHudFrame.reservesMenu(context)) _productionActions(context),
    _cityActions(context),
    if (!AonwHudFrame.reservesMenu(context)) _productionActions(context),
  ];

  List<Widget> _cityActions(BuildContext context) {
    final state = interaction.city;
    if (state == null) return const [];
    return CitySelectionPanel.toolbarActions(
      context,
      state: state,
      enabled: _commandsEnabled,
      onStartManagement: onStartCityManagement,
      onCancelManagement: onCancelCityManagement,
      onOpenEconomy: state.inspection == null
          ? null
          : () => onOpenCityDetail(CityPanelView.economy),
      onOpenStructures: interaction.production?.options == null
          ? null
          : () => onOpenCityDetail(CityPanelView.structures),
      onOpenArtifacts:
          CityPanel.storedArtifactsFor(
            city: city,
            artifacts: player.artifacts,
          ).isEmpty
          ? null
          : () => onOpenCityDetail(CityPanelView.artifacts),
      onOpenObjectives:
          CityPanel.objectivesFor(
            city: city,
            objectives: scene.map.objectives,
          ).isEmpty
          ? null
          : () => onOpenCityDetail(CityPanelView.objectives),
    );
  }

  List<Widget> _productionActions(BuildContext context) {
    final production = interaction.production;
    if (production == null || interaction.city?.managementMode != null) {
      return const [];
    }
    return [
      AonwToolbarButton(
        key: const ValueKey('open-production'),
        label: context.aonwL10n.selectionAction('production'),
        filled:
            AonwHudFrame.reservesMenu(context) &&
            city?.ownedDetails != null &&
            city!.ownedDetails!.productionQueue == null,
        onPressed: production.commandPending ? null : onOpenProduction,
        icon: AonwToolbarIconData.production,
        tooltip: ProductionCopy.of(context).text(ProductionText.title),
      ),
    ];
  }

  List<List<Widget>> _unitGroups(BuildContext context) => [
    if (!interaction.hasExclusiveOrder) ...[
      _foundingActions(context),
      if (!_merchantSupported)
        [
          _moveTargetingButton(
            context,
            active: interaction.moveTargeting,
            onToggle: onToggleMoveTargeting,
            queuedMove: interaction.actionDeck?.options?.queuedMove,
            canCancelOrder:
                _commandsEnabled &&
                interaction.actionDeck?.options?.canCancel == true,
            onCancelOrder: () => onUnitAction(UnitActionKindView.cancel),
          ),
        ],
      _attackActions(context),
      if (_unitOptions(unit!, player, interaction)?.roadAction
          case final action? when !readOnly)
        [_roadButton(context.aonwL10n, action)],
      _workerActions(context),
      _artifactActions(context),
    ] else if (interaction.worker?.options?.bypassReview != null)
      _workerActions(context),
    _unitInspectionActions(context),
    ..._routineUnitGroups(context),
  ];

  List<Widget> _foundingActions(BuildContext context) {
    if (readOnly || !unit!.canOfferCityFounding) return const [];
    return [
      AonwToolbarButton(
        key: const ValueKey('open-city-founding'),
        onPressed: _commandsEnabled ? onOpenCityFounding : null,
        icon: AonwToolbarIconData.foundCity,
        filled: true,
        labelStyle: AonwTextStyles.commandLabel.copyWith(fontSize: 16),
        showLabel: true,
        prominent: true,
        tooltip: CityCopy.of(context).text(CityText.foundingConfirm),
      ),
    ];
  }

  int? get _workerMovementScale {
    final selected = unit;
    if (selected == null || selected.kind != VisibleUnitKind.worker) {
      return null;
    }
    return _unitOptions(selected, player, interaction)?.movementUnitsPerPoint;
  }

  List<Widget> _workerActions(BuildContext context) {
    final worker = interaction.worker;
    if (worker == null) return const [];
    return WorkerPanel.toolbarActions(
      context,
      movementUnitsPerPoint: _workerMovementScale,
      replacementOnly: interaction.hasExclusiveOrder,
      state: worker,
      unit: unit!,
      onOpenChanged: onWorkerOpenChanged,
      onPreview: onWorkerPreview,
      onAction: onWorkerAction,
      readOnly: readOnly,
      enabled: _commandsEnabled || readOnly,
    );
  }

  List<Widget> _artifactActions(BuildContext context) {
    final artifact = interaction.artifact;
    if (artifact == null) return const [];
    return ArtifactPanel.toolbarActions(
      context,
      state: artifact,
      player: player,
      coordinate: coordinate,
      unit: unit,
      city: city,
      onAction: onArtifactAction,
      enabled: _commandsEnabled,
    );
  }

  List<List<Widget>> _routineUnitGroups(BuildContext context) {
    final actionDeck = interaction.actionDeck;
    if (actionDeck == null) return const [];
    return [
      if (!interaction.hasExclusiveOrder) _merchantActions(context),
      ...UnitActionDeck.toolbarGroups(
        context,
        state: actionDeck,
        logistics: interaction.unitLogistics,
        enabled: _commandsEnabled,
        onAction: onUnitAction,
        onCancelActiveOrder: onCancelActiveOrder,
        onLogisticsAction: onUnitLogistics,
        cityNames: {for (final city in player.cities) city.id: city.name},
      ),
    ];
  }
}
