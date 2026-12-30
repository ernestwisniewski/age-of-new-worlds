part of 'map_screen.dart';

extension _MapScreenHud on _MapScreenState {
  Widget _hudFrame(BuildContext context, Widget child) {
    final hasMenu =
        widget.onReturnToMenu != null && !widget.controller.readOnly;
    final guide = widget.controller.firstTurnGuide;
    return AonwHudFrame(
      hasMenu: hasMenu,
      hideSideActions: switch (widget.controller.state) {
        GameSessionReady(:final interaction) =>
          interaction.city?.founderUnitId != null ||
              interaction.worker?.previewedRoad != null,
        _ => false,
      },
      hasGuide: guide != null,
      hasHintMenu:
          hasMenu &&
          guide?.loaded == true &&
          ClientSettingsScope.maybeControllerOf(context)?.isLoaded == true,
      child: _withSupplyControls(child),
    );
  }
}

final class _ReadyMap extends StatelessWidget {
  const _ReadyMap({
    required this.empireNavigation,
    required this.turnReview,
    required this.scene,
    required this.inspection,
    required this.interaction,
    required this.turnPresentations,
    required this.turnAction,
    required this.research,
    required this.diplomacy,
    required this.localAiTurn,
    required this.localHandoff,
    required this.localSave,
    required this.controller,
    required this.interactionEnabled,
    required this.onInput,
    required this.onTurnShortcut,
    required this.onPrimaryTurnAction,
    required this.onNavigateTurn,
    required this.onSelectTurnAction,
    required this.commandActionKey,
    required this.canPanKeyboard,
    required this.onOpenSettings,
    required this.onReturnToMenu,
    required this.flameGame,
    required this.flameGeneration,
    required this.flameFocusNode,
    required this.selectionDockKey,
    required this.supplyLegendKey,
    required this.withdrawalFocus,
    required this.onFocusWithdrawal,
    required this.gamepadNavigation,
    required this.onRetryFlame,
    required this.onSelectHexPaletteIntent,
  });

  final MapScene scene;
  final Widget? turnReview;
  final MapEmpireNavigation empireNavigation;
  final HexInspectionState? inspection;
  final MapInteractionState interaction;
  final TurnPresentationQueue turnPresentations;
  final TurnActionState turnAction;
  final ResearchState research;
  final DiplomacyState diplomacy;
  final LocalAiTurnState localAiTurn;
  final LocalHandoffState localHandoff;
  final LocalSaveState localSave;
  final MapPresentationController controller;
  final bool interactionEnabled;
  final ValueChanged<MapInputCommand> onInput;
  final ValueChanged<MapTurnShortcut> onTurnShortcut;
  final Future<void> Function() onPrimaryTurnAction;
  final ValueChanged<int> onNavigateTurn;
  final Future<void> Function(PendingTurnActionView) onSelectTurnAction;
  final Key commandActionKey;
  final bool Function() canPanKeyboard;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onReturnToMenu;
  final AonwFlameGame flameGame;
  final int flameGeneration;
  final FocusNode flameFocusNode;
  final GlobalKey selectionDockKey;
  final GlobalKey supplyLegendKey;
  final FocusNode withdrawalFocus;
  final void Function(MapHexCoordinate, bool) onFocusWithdrawal;
  final MapGamepadNavigation gamepadNavigation;
  final VoidCallback onRetryFlame;
  final ValueChanged<MapHexSelectionPaletteIntent> onSelectHexPaletteIntent;

  bool get _terminal =>
      !controller.readOnly && scene.player.turnView.outcome.isTerminal;

  bool get _blocksGameplay => localHandoff.blocksGameplay || _terminal;

  bool get _productionOpen =>
      interactionEnabled &&
      !_blocksGameplay &&
      !controller.networkConnection.blocksGameplay &&
      interaction.production?.overlayOpen == true &&
      scene.player.controlledCityById(interaction.production!.cityId) != null;

  bool get _turnResearchOpen =>
      !controller.readOnly && interaction.researchFocused;

  bool get _turnProductionOpen =>
      _productionOpen && interaction.production?.catalogOpen == true;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _notices(context),
      if (_productionOpen) _production(),
      if (turnReview case final review?) Positioned.fill(child: review),
      Positioned.fill(
        child: LocalHandoffOverlay(
          state: localHandoff,
          playerColorValue: scene.player.participants
              .where((player) => player.id == localHandoff.playerId)
              .firstOrNull
              ?.colorValue,
          turnNumber: scene.player.turn,
          onConfirm: controller.confirmLocalHandoff,
          onRetry: controller.retryLocalHandoff,
        ),
      ),
      if (_terminal)
        Positioned.fill(
          child: MatchOutcomeOverlay(
            outcome: scene.player.turnView.outcome,
            turnNumber: scene.player.turnView.number,
            playerColors: {
              for (final player in scene.player.participants)
                player.id: player.colorValue,
            },
            actorPlayerId: scene.player.actorPlayerId,
            playerNames: {
              for (final player in scene.player.participants)
                player.id: player.name,
            },
            progress: scene.player.victory,
            onReturnToMenu: onReturnToMenu,
          ),
        ),
      Positioned.fill(
        child: MapGamepadFocusRing(navigation: gamepadNavigation),
      ),
    ],
  );

  Widget _production() => Positioned.fill(
    child: ProductionRequirementInspector(
      key: ValueKey((
        controller,
        scene.player.actorPlayerId,
        scene.player.stamp.mapHash,
        scene.player.stamp.rulesetHash,
        interaction.production!.cityId,
      )),
      contextKey: (
        interaction.production!.cityId,
        interaction.production!.inspection?.correlationId,
      ),
      player: scene.player,
      research: research,
      child: ProductionOverlay(
        returnButton: empireNavigation.productionReturn(controller),
        inventory: scene.player.economy.strategicResourceInventory,
        state: interaction.production!,
        cityName: scene.player
            .controlledCityById(interaction.production!.cityId)!
            .name,
        treasury: scene.player.economy.gold,
        enabled:
            !controller.readOnly &&
            !(interaction.city?.loading ?? false) &&
            !(interaction.city?.commandPending ?? false),
        onAction: controller.executeProductionAction,
        onInspect: controller.inspectProduction,
        onClose: () => controller.setProductionCatalogOpen(false),
        turnCommand: _turnProductionOpen
            ? _bottomDock(commandOnly: true)
            : null,
      ),
    ),
  );

  bool get _previewingRoute =>
      turnReview is TurnRouteRiskDialog &&
      (turnReview as TurnRouteRiskDialog).mapPreview != null;

  bool get _covered => _blocksGameplay || _productionOpen || turnReview != null;

  Widget _notices(BuildContext context) => DiplomacyNoticeHost(
    player: scene.player,
    session: controller,
    state: diplomacy,
    enabled: !controller.readOnly,
    blocked:
        _covered ||
        !interactionEnabled ||
        localAiTurn.blocksGameplay ||
        controller.networkConnection.blocksGameplay,
    onAction: controller.executeDiplomacyAction,
    child: ExcludeFocus(
      excluding: _covered,
      child: ExcludeSemantics(
        excluding: _covered,
        child: TooltipVisibility(visible: !_covered, child: _gameplay(context)),
      ),
    ),
  );

  Widget _gameplay(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned.fill(
        child: FlameMapViewport(
          scene: scene,
          interaction: interaction,
          onInput: onInput,
          onTurnShortcut: onTurnShortcut,
          canPan: canPanKeyboard,
          cameraOnly: _previewingRoute,
          game: flameGame,
          generation: flameGeneration,
          focusNode: flameFocusNode,
          onRetry: onRetryFlame,
        ),
      ),
      if (!_supplyObscured)
        MapSupplyLegend(
          key: supplyLegendKey,
          player: scene.player,
          interaction: interaction,
        ),
      Positioned.fill(
        key: const ValueKey('map-supply-changes'),
        child: MapSupplyNotice(
          player: scene.player,
          session: controller.clientSessionIdentity?.instance ?? controller,
          reset: controller.readOnly || _blocksGameplay,
          blocked: _supplyObscured,
        ),
      ),
      if (!_previewingRoute) ..._mapHud(context),
      NetworkGameStatusOverlay(
        connection: controller.networkConnection,
        onReconnect: controller.reconnectNetworkMatch,
      ),
    ],
  );

  bool get _supplyObscured =>
      _covered ||
      inspection != null ||
      !interactionEnabled ||
      _turnResearchOpen ||
      localAiTurn.blocksGameplay ||
      controller.networkConnection.blocksGameplay ||
      turnPresentations.active != null;

  List<Widget> _mapHud(BuildContext context) => [
    if (!AonwHudFrame.reservesMenu(context))
      const Positioned.fill(child: AonwHudMapVignette()),
    const Positioned.fill(child: AonwHudTopFade()),
    if (!controller.readOnly && !_blocksGameplay && !localAiTurn.inFlight)
      TurnBanner(
        key: ObjectKey(
          controller.clientSessionIdentity?.instance ?? controller,
        ),
        presentation: turnPresentations.active,
        superseded: turnPresentations.pending.isNotEmpty,
        onFinished: controller.completeTurnPresentation,
      ),
    if (!AonwHudFrame.hidesSideActions(context)) ..._mapActions(context),
    if (!_turnProductionOpen && !_turnResearchOpen)
      Positioned.fill(
        key: const ValueKey('map-bottom-dock-layer'),
        child: _bottomDock(),
      ),
    ..._featureOverlays(context),
    if (inspection case final value? when interactionEnabled)
      _inspection(value),
  ];

  Widget _inspection(HexInspectionState value) {
    if (value case UnitInspectionReady(:final unit)
        when interaction.selectedUnitId == unit.id &&
            scene.player.controlledUnitById(unit.id) != null) {
      return MapUnitDetails(
        key: ObjectKey(unit),
        scene: scene,
        interaction: interaction,
        unit: unit,
        onClose: controller.closeHexInspection,
      );
    }
    return HexInspectionOverlay(
      state: value,
      scene: scene,
      anchor: flameGame.mapCamera.screenForHex(value.coordinate),
      onClose: controller.closeHexInspection,
      onRetry: () => controller.inspectHex(value.coordinate),
      onSelectTarget: onSelectHexPaletteIntent,
    );
  }

  List<Widget> _featureOverlays(BuildContext context) => [
    Positioned.fill(
      key: const ValueKey('map-hud-panels-layer'),
      child: MapGamepadRegion(
        section: MapHudSection.globalActions,
        child: MapHudPanels(
          empireNavigation: empireNavigation,
          menu: _hasOptionsMenu ? _menu : null,
          optionsBuilder: _hasOptionsMenu ? _options : null,
          onFocus: flameGame.mapCamera.centerOnHex,
          onFocusUnit: (unit) => _focusUnitMarker(flameGame, controller, unit),
          onSelectTurnAction: onSelectTurnAction,
          blocked: !interactionEnabled,
          scene: scene,
          research: research,
          diplomacy: diplomacy,
          controller: controller,
          turnCommand: _turnResearchOpen && !_turnProductionOpen
              ? _bottomDock(commandOnly: true)
              : null,
        ),
      ),
    ),
  ];
}
