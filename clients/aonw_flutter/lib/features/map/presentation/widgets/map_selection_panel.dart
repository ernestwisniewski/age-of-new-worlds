part of 'map_selection_overlay.dart';

final class _MapSelectionPanel extends StatelessWidget {
  const _MapSelectionPanel({
    required this.selectionIdentity,
    required this.coordinate,
    required this.actions,
    required this.interaction,
    required this.readOnly,
    required this.unit,
    required this.city,
    required this.scene,
    required this.hiddenResources,
    required this.movementTip,
    required this.withdrawal,
    required this.onInspect,
    required this.onInspectTerrain,
    required this.cityPanelController,
    required this.detailRequest,
    required this.onOpenCityDetail,
    required this.unitPanelView,
    required this.onToggleArmyDetail,
    required this.onCloseArmyDetail,
    required this.armyFocusNode,
    required this.onToggleMoveTargeting,
    required this.onStartAttackTargeting,
    required this.attackFocusNode,
    required this.merchantRouteFocusNode,
    required this.merchantTravelFocusNode,
    required this.onStartMerchantSelection,
    required this.canStartMerchantRoute,
    required this.canStartMerchantTravel,
    required this.onCancelMerchantSelection,
    required this.onMerchantDestination,
    required this.onCancelMerchantOrder,
    required this.onCancelActiveOrder,
    required this.onUnitAction,
    required this.onUnitLogistics,
    required this.onArmyDetach,
    required this.onWorkerAction,
    required this.onWorkerOpenChanged,
    required this.onWorkerPreview,
    required this.onConfirmCombat,
    required this.onCityConquestAction,
    required this.onOpenCityFounding,
    required this.onToggleCityFoundingHex,
    required this.onConfirmCityFounding,
    required this.onCancelCityFounding,
    required this.onStartCityManagement,
    required this.onCancelCityManagement,
    required this.onOpenProduction,
    required this.onInspectCityStructure,
    required this.onArtifactAction,
  });

  final Object selectionIdentity;
  final MapHexCoordinate coordinate;
  final ({Widget? confirmation, Widget? cancel})? actions;
  final bool readOnly;
  final MapInteractionState interaction;
  final VisibleUnitView? unit;
  final CityView? city;
  final MapScene scene;
  PlayerMapView get player => scene.player;
  final Set<MapResource> hiddenResources;
  final Widget? movementTip;
  final _WithdrawalTileHint? withdrawal;
  MapTileView? get tile => scene.knownTileAt(coordinate);
  final VoidCallback onInspect;
  final VoidCallback onInspectTerrain;
  final CityPanelController cityPanelController;
  final Object? detailRequest;
  final ValueChanged<CityPanelView> onOpenCityDetail;
  final _UnitPanelView unitPanelView;
  final VoidCallback onToggleArmyDetail;
  final VoidCallback onCloseArmyDetail;
  final FocusNode armyFocusNode;
  final VoidCallback? onToggleMoveTargeting;
  final VoidCallback? onStartAttackTargeting;
  final FocusNode attackFocusNode;
  final FocusNode merchantRouteFocusNode;
  final FocusNode merchantTravelFocusNode;
  final ValueChanged<MerchantSelectionMode> onStartMerchantSelection;
  final bool canStartMerchantRoute;
  final bool canStartMerchantTravel;
  final VoidCallback? onCancelMerchantSelection;
  final ValueChanged<String>? onMerchantDestination;
  final VoidCallback? onCancelMerchantOrder;
  final VoidCallback? onCancelActiveOrder;
  final ValueChanged<UnitActionKindView> onUnitAction;
  final ValueChanged<UnitLogisticsActionView> onUnitLogistics;
  final ValueChanged<UnitLogisticsActionView>? onArmyDetach;
  final ValueChanged<WorkerActionView> onWorkerAction;
  final ValueChanged<bool> onWorkerOpenChanged;
  final ValueChanged<FieldImprovementKind> onWorkerPreview;
  final VoidCallback onConfirmCombat;
  final ValueChanged<CityConquestActionView> onCityConquestAction;
  final VoidCallback onOpenCityFounding;
  final ValueChanged<MapHexCoordinate> onToggleCityFoundingHex;
  final VoidCallback onConfirmCityFounding;
  final VoidCallback onCancelCityFounding;
  final ValueChanged<CityManagementMode> onStartCityManagement;
  final VoidCallback onCancelCityManagement;
  final VoidCallback onOpenProduction;
  final ValueChanged<ProductionTargetView> onInspectCityStructure;
  final ValueChanged<ArtifactActionView> onArtifactAction;

  @override
  Widget build(BuildContext context) {
    if (interaction.unitLogistics?.merchantSelection != null) {
      return _merchantPanel(context);
    }
    if (_useCompactArmy(context)) {
      return _compactArmy(context);
    }
    return MapSelectionSection(
      onOpenTile: _plainTile(context) ? onInspectTerrain : null,
      hint: withdrawal == null
          ? movementTip
          : withdrawal!.aboveToolbar(context),
      decisionOnly: _decisionOnly,
      title: _title(context.aonwL10n),
      leading: _thumbnail(context),
      subtitle: _subtitle(context.aonwL10n),
      orderStatus: _orderStatus(context) ?? _compactCityOrder(context),
      overview: _cityOverview(context),
      contextActions: interaction.worker?.previewedRoad == null
          ? _contextActions(context)
          : const [],
      toolbar: _toolbar(context),
      detailRequest: interaction.movementError ?? detailRequest,
      actions: actions?.confirmation,
      headerAction: _decisionOwnsToolbar ? actions?.cancel : null,
      identity: selectionIdentity,
      decisionOpen: _decisionOpen,
      child: _details(),
    );
  }

  // An embedded map can keep the only cancel button in its unit header.
  bool get _decisionOnly =>
      actions?.confirmation != null &&
      actions?.cancel == null &&
      (interaction.city?.founderUnitId != null ||
          interaction.worker?.previewedRoad != null);

  bool get _decisionOpen =>
      interaction.route != null ||
      interaction.attackTargeting != null ||
      interaction.combat != null ||
      interaction.city?.founderUnitId != null ||
      interaction.city?.managementMode != null ||
      interaction.worker?.actionsOpen == true ||
      _feedbackOpen;

  Widget _details() {
    if (interaction.worker?.previewedRoad != null) return _unitControls();
    if (unitPanelView == _UnitPanelView.army && unit != null) {
      return ArmyDetailPanel(
        unit: unit!,
        player: player,
        logistics: interaction.unitLogistics,
        enabled: _commandsEnabled && interaction.combat?.commandPending != true,
        onDetach: onArmyDetach,
        onClose: onCloseArmyDetail,
      );
    }
    return _summaryDetails();
  }

  Widget _summaryDetails() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (interaction.attackTargeting != null)
        _AttackTargetingInstruction(
          selected: interaction.combat?.preview != null,
          noTargets:
              interaction.actionDeck?.options?.attack.targets.isEmpty == true,
        ),
      if (!readOnly &&
          interaction.route != null &&
          withdrawal?.assessed != true)
        if (routeWithdrawalRisk(interaction, player) case final risk?)
          _RouteWithdrawalWarning(risk),
      ?withdrawal?.child,
      if (interaction.selectedUnitId != null) _unitControls(),
      _featureControls(),
    ],
  );

  Widget _featureControls() => _SelectionFeatureControls(
    readOnly: readOnly,
    coordinate: coordinate,
    interaction: interaction,
    unit: unit,
    city: city,
    scene: scene,
    onConfirmCombat: onConfirmCombat,
    onCityConquestAction: onCityConquestAction,
    onToggleCityFoundingHex: onToggleCityFoundingHex,
    onConfirmCityFounding: onConfirmCityFounding,
    onCancelCityFounding: onCancelCityFounding,
    onStartCityManagement: onStartCityManagement,
    onCancelCityManagement: onCancelCityManagement,
    onInspectCityStructure: onInspectCityStructure,
    onArtifactAction: onArtifactAction,
    cityPanelController: cityPanelController,
  );

  String _title(AonwLocalizations l10n) {
    if (unit case final value?) {
      final kind = l10n.presentationName(value.kind.name);
      final name = _customUnitName(value, kind);
      return name == null ? kind : '$name · $kind';
    }
    return city?.name ??
        (tile == null
            ? l10n.unexploredTile
            : l10n.hexInspectionTerrain(tile!.displayTerrain.name));
  }

  List<MapSelectionContextAction> _contextActions(BuildContext context) {
    final l10n = context.aonwL10n;
    return [
      if (unit != null || (city != null && AonwHudFrame.reservesMenu(context)))
        (
          icon: AonwToolbarIconData.info,
          label: l10n.hexInspectionText('description'),
          onTap: onInspect,
        ),
      if (tile != null && (unit != null || city == null))
        (
          icon: AonwToolbarIconData.terrain,
          label: unit != null
              ? l10n.hexInspectionText('terrain')
              : l10n.tileDetails,
          onTap: onInspectTerrain,
        ),
    ];
  }

  Widget? _thumbnail(BuildContext context) {
    final size =
        42 +
        ((MediaQuery.textScalerOf(context).scale(1) - 1) * 18).clamp(0.0, 14.0);
    if (unit case final selected? when AonwHudFrame.reservesMenu(context)) {
      return ExcludeSemantics(
        child: AonwUnitPortrait(
          sequence: MapSpriteCatalog.idleUnitSequence(selected.kind),
          size: size,
        ),
      );
    }
    final frame = _selectionFrame;
    if (frame == null) {
      return AonwHudFrame.reservesMenu(context)
          ? Icon(
              Icons.question_mark_rounded,
              color: AonwMapStyle.muted,
              size: size * .6,
            )
          : null;
    }
    final image = AonwSpriteThumbnail(
      frame: frame,
      size: size,
      fit: city != null && unit == null ? BoxFit.cover : BoxFit.contain,
      cropToContent: unit != null,
      raised: unit != null,
    );
    return ExcludeSemantics(
      child: city != null && AonwHudFrame.reservesMenu(context)
          ? ClipRRect(borderRadius: BorderRadius.circular(8), child: image)
          : image,
    );
  }

  SpriteFrameId? get _selectionFrame {
    if (unit case final selected?) {
      return MapSpriteCatalog.idleUnitSequence(selected.kind).frame(0);
    }
    if (city case final selected?) return MapSpriteCatalog.city(selected);
    if (tile case final selected?) {
      return MapSpriteCatalog.terrainFrame(selected.displayTerrain);
    }
    return null;
  }

  String _subtitle(AonwLocalizations l10n) {
    if (unit case final value?) {
      final options = _unitOptions(value, player, interaction);
      final movement = _movementLabel(l10n, options);
      final health = _unitHealth(value, options);
      return switch (health) {
        (final hp?, final maxHp?) => l10n.unitSelectionMovementHpSubtitle(
          movement,
          hp,
          maxHp,
        ),
        _ => l10n.unitSelectionMovementSubtitle(movement),
      };
    }
    if (city?.ownedDetails case final details?) {
      return '${l10n.cityText('population')}: ${details.population}';
    }
    final terrain = tile;
    if (terrain == null) return '';
    if (city != null) {
      return l10n.hexInspectionTerrain(terrain.displayTerrain.name);
    }
    return terrain
        .visibleResources(
          hidden: hiddenResources,
          discovered: player.fog.discoveredResources[coordinate],
        )
        .map((resource) => l10n.presentationName(resource.name))
        .join(' · ');
  }

  UnitActionOptionsView? get _routeOptions {
    final selected = unit;
    if (selected == null || interaction.currentRouteFor(player) == null) {
      return null;
    }
    return _unitOptions(selected, player, interaction);
  }

  Widget _unitControls() => _SelectedUnitControls(
    routeOptions: _routeOptions,
    movementUnitsPerPoint: _workerMovementScale,
    readOnly: readOnly,
    interaction: interaction,
    unit: unit,
    cityNames: {for (final city in player.cities) city.id: city.name},
    onUnitAction: onUnitAction,
    onUnitLogistics: onUnitLogistics,
    onWorkerAction: onWorkerAction,
    onWorkerOpenChanged: onWorkerOpenChanged,
    onWorkerPreview: onWorkerPreview,
  );
}
