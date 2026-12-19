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
    required this.player,
    required this.objectives,
    required this.tile,
    required this.onInspect,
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
  final PlayerMapView player;
  final List<MapObjectiveView> objectives;
  final MapTileView? tile;
  final VoidCallback onInspect;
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
      title: _title(context.aonwL10n),
      leading: _thumbnail(context),
      subtitle: _subtitle(context.aonwL10n),
      contextLabels: _contextLabels(context.aonwL10n),
      onInspectContext: onInspect,
      toolbar: _toolbar(context),
      detailRequest: detailRequest,
      actions: actions?.confirmation,
      headerAction: _decisionOwnsToolbar ? actions?.cancel : null,
      identity: selectionIdentity,
      decisionOpen: _decisionOpen,
      child: _details(),
    );
  }

  bool get _decisionOpen =>
      interaction.route != null ||
      interaction.attackTargeting != null ||
      interaction.combat != null ||
      interaction.city?.founderUnitId != null ||
      interaction.city?.managementMode != null ||
      interaction.worker?.actionsOpen == true ||
      _feedbackOpen;

  Widget _details() {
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
        ),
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
    player: player,
    objectives: objectives,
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
      final name = value.name.trim();
      final isDefault =
          name.isEmpty ||
          name == kind ||
          name.replaceAll(' ', '').toLowerCase() ==
              value.kind.name.toLowerCase();
      return (isDefault ? kind : '$name · $kind').toUpperCase();
    }
    return city?.name ?? l10n.hexLabel(coordinate.col, coordinate.row);
  }

  List<String> _contextLabels(AonwLocalizations l10n) =>
      city != null && unit == null
      ? const []
      : [
          l10n.hexInspectionText('description'),
          if (tile != null) l10n.hexInspectionText('terrain'),
          if (unit == null && tile != null) ...[
            l10n.hexInspectionText('resources'),
            l10n.selectionContextImprovements,
          ],
        ];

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
    final frame = unit != null
        ? MapSpriteCatalog.idleUnitSequence(unit!.kind).frame(0)
        : city != null
        ? MapSpriteCatalog.city(city!)
        : tile != null
        ? MapSpriteCatalog.terrainFrame(tile!.displayTerrain)
        : null;
    return frame == null
        ? null
        : ExcludeSemantics(
            child: AonwSpriteThumbnail(
              frame: frame,
              size: size,
              fit: city != null && unit == null ? BoxFit.cover : BoxFit.contain,
              cropToContent: unit != null,
              raised: unit != null,
            ),
          );
  }

  String _subtitle(AonwLocalizations l10n) {
    if (unit case final value?) {
      final options = _unitOptions(value);
      final movement = _movementLabel(l10n, options);
      final health = switch ((options?.hitPoints, options?.maximumHitPoints)) {
        (final current?, final maximum?) => (current, maximum),
        _ => (value.hitPoints, value.maximumHitPoints),
      };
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
      return '${l10n.cityText('population')}: ${details.population} · '
          '${l10n.hexLabel(coordinate.col, coordinate.row)}';
    }
    return tile == null
        ? ''
        : l10n.hexInspectionTerrain(tile!.displayTerrain.name);
  }

  UnitActionOptionsView? _unitOptions(VisibleUnitView value) {
    final deck = interaction.actionDeck;
    final options = deck?.options;
    if (deck == null || deck.loading || options == null) return null;
    if (deck.unitId != value.id ||
        options.unitId != value.id ||
        value.ownerPlayerId != player.actorPlayerId) {
      return null;
    }
    return _matchesPlayer(options.stamp) ? options : null;
  }

  bool _matchesPlayer(SessionStampView stamp) {
    final current = player.stamp;
    return stamp.revision == current.revision &&
        stamp.stateDigest == current.stateDigest &&
        stamp.mapHash == current.mapHash &&
        stamp.rulesetHash == current.rulesetHash;
  }

  String _movementLabel(
    AonwLocalizations l10n,
    UnitActionOptionsView? options,
  ) {
    if (options == null) return '—';
    final points = _movementFormatter(l10n, options);
    final current = points(options.movementUnits);
    final maximum = options.maximumMovementUnits;
    return maximum == null ? current : '$current/${points(maximum)}';
  }

  UnitActionOptionsView? get _routeOptions {
    final route = interaction.route;
    final selected = unit;
    if (route == null ||
        selected == null ||
        route.unitId != selected.id ||
        !_matchesPlayer(route.stamp)) {
      return null;
    }
    return _unitOptions(selected);
  }

  Widget _unitControls() => _SelectedUnitControls(
    routeOptions: _routeOptions,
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
