part of 'map_selection_overlay.dart';

final class _MapSelectionOverlayState extends State<MapSelectionOverlay>
    with WidgetsBindingObserver {
  final _cityPanelController = CityPanelController();
  var _detailRevision = 0;
  _UnitPanelView _unitPanelView = _UnitPanelView.summary;
  final _armyActionFocus = FocusNode(debugLabel: 'AoNW Army inspection');
  final _attackActionFocus = FocusNode(debugLabel: 'AoNW Attack action');
  final _merchantRouteFocus = FocusNode(debugLabel: 'AoNW Merchant route');
  final _merchantTravelFocus = FocusNode(debugLabel: 'AoNW Merchant journey');
  Object? _merchantFocusRequest;
  late final _attackPointerHandler = _attackFocusPointer;
  late final _attackKeyHandler = _attackFocusKeyboard;
  late final _attackFocusListener = _attackFocusChanged;
  late final _attackCursorListener = _cancelAttackFocus;
  ({Object selection, Object instance})? _attackFocusRequest;
  ({Object selection, Object instance})? _attackFocusScheduled;
  late Object _attackSelectionScope;
  FocusNode? _attackFocusBaseline;
  bool _attackFocusWatching = false;
  late Object _selectionIdentity;
  bool _confirmingInfrastructure = false;

  MapScene get scene => widget.scene;
  MapInteractionState get interaction => widget.interaction;
  MapPresentationController get controller => widget.controller;

  Object _identity(MapSelectionOverlay overlay) => (
    overlay.controller.clientSessionIdentity?.instance ?? overlay.controller,
    overlay.scene.map.mapId,
    overlay.scene.map.contentHash,
    overlay.scene.player.actorPlayerId,
    overlay.interaction.selected,
    overlay.interaction.selectedUnitId,
  );

  @override
  void initState() {
    super.initState();
    _selectionIdentity = _identity(widget);
    _startAttackFocusObservation();
  }

  @override
  void didUpdateWidget(MapSelectionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final identity = _identity(widget);
    _updateAttackFocusRestoration(oldWidget, identity);
    _updateMerchantFocusRestoration(oldWidget);
    if (_selectionIdentity != identity) {
      _cityPanelController.value = CityPanelView.summary;
      _unitPanelView = _UnitPanelView.summary;
      _detailRevision = 0;
    }
    if (!ArmyDetailPanel.supportsInspection(_selectedUnit) ||
        interaction.attackTargeting != null) {
      _unitPanelView = _UnitPanelView.summary;
    }
    if (interaction.unitLogistics?.merchantSelection != null) {
      _unitPanelView = _UnitPanelView.summary;
    }
    _selectionIdentity = identity;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) {
      _cancelAttackFocus();
      _cancelMerchantFocus();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _cancelAttackFocus();
      _cancelMerchantFocus();
    }
  }

  @override
  void dispose() {
    _cityPanelController.dispose();
    _stopAttackFocusObservation();
    _attackActionFocus.dispose();
    _armyActionFocus.dispose();
    _merchantRouteFocus.dispose();
    _merchantTravelFocus.dispose();
    super.dispose();
  }

  void _openCityDetail(CityPanelView view) => setState(() {
    _cityPanelController.value = view;
    _detailRevision++;
  });

  void _transitionUnitPanel(_UnitPanelView view, {bool expand = false}) =>
      setState(() {
        _unitPanelView = view;
        if (expand) _detailRevision++;
      });

  @override
  Widget build(BuildContext context) {
    final selected = interaction.selected;
    if (selected == null) {
      return MapBottomDockLayout.commandOf(context) ?? const SizedBox.shrink();
    }
    return _withCombatPreview(
      Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onSelectionKeyEvent,
        child: MapGamepadRegion(
          section: MapHudSection.selectionActions,
          priority: _armyDetailOpen || _merchantSelectionOpen
              ? MapGamepadPriority.panel
              : MapGamepadPriority.hud,
          allowsTurnNavigation: _merchantSelectionOpen,
          onCancel: _merchantSelectionOpen
              ? _cancelMerchantSelection
              : _armyDetailOpen
              ? _closeArmyDetail
              : null,
          child: FirstTurnGuideTarget(
            anchor: FirstTurnGuideAnchor.selection,
            child: _panel(context, selected, interaction.city),
          ),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context, MapHexCoordinate hex, CityState? draft) =>
      _MapSelectionPanel(
        selectionIdentity: _selectionIdentity,
        readOnly: controller.readOnly,
        coordinate: hex,
        interaction: interaction,
        unit: _selectedUnit,
        city: _selectedCity(hex),
        scene: scene,
        movementTip: FirstTurnGuideOverlay.movementTip(controller),
        withdrawal: widget._withdrawalHint(),
        hiddenResources: _hiddenResources,
        onInspect: _inspectSelection(hex),
        onInspectTerrain: _inspectSelection(hex, terrain: true),
        cityPanelController: _cityPanelController,
        detailRequest: _detailRevision == 0 ? null : _detailRevision,
        onOpenCityDetail: _openCityDetail,
        unitPanelView: _unitPanelView,
        onToggleArmyDetail: _toggleArmyDetail,
        onCloseArmyDetail: _closeArmyDetail,
        armyFocusNode: _armyActionFocus,
        actions: _selectionActions(context, interaction, controller),
        onToggleMoveTargeting: controller.canToggleMoveTargeting
            ? controller.toggleMoveTargeting
            : null,
        onStartAttackTargeting: controller.canStartAttackTargeting
            ? controller.startAttackTargeting
            : null,
        attackFocusNode: _attackActionFocus,
        merchantRouteFocusNode: _merchantRouteFocus,
        merchantTravelFocusNode: _merchantTravelFocus,
        canStartMerchantRoute: controller.canStartMerchantSelection(
          MerchantSelectionMode.tradeRoute,
        ),
        canStartMerchantTravel: controller.canStartMerchantSelection(
          MerchantSelectionMode.travelToCity,
        ),
        onStartMerchantSelection: _merchantStartCallback,
        onCancelMerchantSelection: controller.canCancelMerchantSelection
            ? _merchantCancelCallback
            : null,
        onMerchantDestination: _merchantDestinationCallback,
        onCancelMerchantOrder: _merchantOrderCancelCallback,
        onCancelActiveOrder: _capturedActiveOrderCancelCallback(),
        onUnitAction: _capturedUnitActionCallback(),
        onUnitLogistics: controller.executeUnitLogistics,
        onArmyDetach: _armyDetachCallback,
        onWorkerAction: controller.executeWorkerAction,
        onWorkerOpenChanged: controller.setWorkerActionsOpen,
        onWorkerPreview: _previewWorker,
        onConfirmCombat: controller.confirmCombat,
        onCityConquestAction: controller.setCityConquestAction,
        onOpenCityFounding: controller.openCityFounding,
        onToggleCityFoundingHex: (target) =>
            controller.toggleCityFoundingHex(target, draft),
        onConfirmCityFounding: () => controller.confirmCityFounding(draft),
        onCancelCityFounding: () => controller.cancelCityFounding(draft),
        onStartCityManagement: controller.startCityManagement,
        onCancelCityManagement: controller.cancelCityManagement,
        onOpenProduction: () => _openProduction(context),
        onInspectCityStructure: controller.inspectProduction,
        onArtifactAction: controller.executeArtifactAction,
      );

  Set<MapResource> get _hiddenResources =>
      hiddenMapResourcesFor(scene.player, switch (controller.state) {
        GameSessionReady(:final research) => research.options,
        _ => null,
      });

  VoidCallback _inspectSelection(MapHexCoordinate hex, {bool terrain = false}) {
    final unit = _selectedUnit;
    final selection = _selectionIdentity;
    return () {
      if (!mounted || selection != _selectionIdentity) return;
      if (terrain) {
        controller.inspectHex(hex);
      } else if (unit == null) {
        controller.inspectMapCoordinate(hex);
      } else {
        controller.inspectSelectedUnit(unit.id);
      }
    };
  }

  ValueChanged<UnitActionKindView> _capturedUnitActionCallback() {
    final options = interaction.actionDeck?.options;
    final intents = {
      if (options != null)
        for (final action in UnitActionKindView.values)
          action: ?controller.captureUnitAction(
            action,
            expectedOptions: options,
          ),
    };
    return (action) {
      final intent = intents[action];
      if (!mounted || intent == null) return;
      if (action.affectsRoad || action.affectsImprovement) {
        unawaited(_confirmInfrastructureAction(intent));
      } else {
        controller.executeUnitActionIntent(intent: intent);
      }
    };
  }

  VoidCallback? _capturedActiveOrderCancelCallback() {
    final options = interaction.actionDeck?.options;
    final order = options?.activeOrder;
    if (options == null || order == null) return null;
    final intent = controller.captureActiveOrderCancellation(
      expectedOptions: options,
      expectedOrder: order,
    );
    return intent == null
        ? null
        : () => controller.cancelActiveOrder(intent: intent);
  }

  VisibleUnitView? get _selectedUnit => interaction.selectedUnitId == null
      ? null
      : scene.player.controlledUnitById(interaction.selectedUnitId!);

  CityView? _selectedCity(MapHexCoordinate selected) =>
      interaction.city?.cityId == null
      ? scene.player.cityAt(selected)
      : scene.player.cityById(interaction.city!.cityId!);

  void _previewWorker(FieldImprovementKind kind) =>
      controller.previewWorkerImprovement(interaction.worker!.unitId, kind);

  void _openProduction(BuildContext context) {
    context.playGameSound(GameSoundCue.uiPanelOpen);
    controller.setProductionCatalogOpen(true);
  }
}
