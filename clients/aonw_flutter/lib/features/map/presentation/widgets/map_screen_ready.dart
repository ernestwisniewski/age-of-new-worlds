part of 'map_screen.dart';

final class _ReadyMap extends StatelessWidget {
  const _ReadyMap({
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
    required this.gamepadNavigation,
    required this.onRetryFlame,
    required this.onSelectHexPaletteIntent,
  });

  final MapScene scene;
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
  final ValueChanged<PendingTurnActionView> onSelectTurnAction;
  final Key commandActionKey;
  final bool Function() canPanKeyboard;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onReturnToMenu;
  final AonwFlameGame flameGame;
  final int flameGeneration;
  final FocusNode flameFocusNode;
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
        inventory: scene.player.economy.strategicResourceInventory,
        state: interaction.production!,
        cityName: scene.player
            .controlledCityById(interaction.production!.cityId)!
            .name,
        treasury: scene.player.economy.gold,
        enabled:
            !controller.readOnly &&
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

  Widget _notices(BuildContext context) => DiplomacyNoticeHost(
    player: scene.player,
    session: controller,
    state: diplomacy,
    enabled: !controller.readOnly,
    blocked:
        _blocksGameplay ||
        _productionOpen ||
        !interactionEnabled ||
        localAiTurn.blocksGameplay ||
        controller.networkConnection.blocksGameplay,
    onAction: controller.executeDiplomacyAction,
    child: ExcludeFocus(
      excluding: _blocksGameplay || _productionOpen,
      child: ExcludeSemantics(
        excluding: _blocksGameplay || _productionOpen,
        child: TooltipVisibility(
          visible: !_blocksGameplay && !_productionOpen,
          child: _gameplay(context),
        ),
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
          game: flameGame,
          generation: flameGeneration,
          focusNode: flameFocusNode,
          onRetry: onRetryFlame,
        ),
      ),
      if (!AonwHudFrame.reservesMenu(context))
        const Positioned.fill(child: AonwHudMapVignette()),
      const Positioned.fill(child: AonwHudTopFade()),
      if (!controller.readOnly)
        TurnBanner(
          presentation: turnPresentations.active,
          onFinished: controller.completeTurnPresentation,
        ),
      ..._mapActions(context),
      if (onReturnToMenu case final leave? when !controller.readOnly)
        _menu(context, leave),
      if (!_turnProductionOpen && !_turnResearchOpen)
        Positioned.fill(
          key: const ValueKey('map-bottom-dock-layer'),
          child: _bottomDock(),
        ),
      ..._featureOverlays(),
      if (inspection case final value? when interactionEnabled)
        HexInspectionOverlay(
          state: value,
          scene: scene,
          anchor: flameGame.mapCamera.screenForHex(value.coordinate),
          onClose: controller.closeHexInspection,
          onRetry: () => controller.inspectHex(value.coordinate),
          onSelectTarget: onSelectHexPaletteIntent,
        ),
      NetworkGameStatusOverlay(
        connection: controller.networkConnection,
        onReconnect: controller.reconnectNetworkMatch,
      ),
    ],
  );

  Widget _menu(BuildContext context, VoidCallback leave) => Positioned(
    top: MediaQuery.paddingOf(context).top + 5,
    left: MediaQuery.paddingOf(context).left + 10,
    child: MapGamepadRegion(
      section: MapHudSection.menu,
      child: _MapMenuButton(
        enabled:
            interactionEnabled &&
            !_blocksGameplay &&
            !localSave.inFlight &&
            !localAiTurn.blocksGameplay &&
            !turnAction.inFlight &&
            !interaction.movementPending,
        controller: controller,
        onReturnToMenu: leave,
      ),
    ),
  );

  List<Widget> _mapActions(BuildContext context) => [
    if (onOpenSettings case final openSettings?)
      Positioned(
        top: AonwHudSideMenuLayout.top(context),
        left: AonwHudSideMenuLayout.left(context),
        child: MapGamepadRegion(
          section: MapHudSection.menu,
          child: FirstTurnGuideTarget(
            anchor: FirstTurnGuideAnchor.menu,
            child: AonwHudIconButton(
              key: const ValueKey('open-settings'),
              tooltip: context.aonwL10n.openSettings,
              onPressed: openSettings,
              icon: const MapOptionsGlyph(),
            ),
          ),
        ),
      ),
    ..._separators(context),
    if (!controller.readOnly &&
        controller.networkConnection.phase ==
            NetworkGameConnectionPhase.inactive)
      Positioned(
        top: AonwHudSideMenuLayout.actionTop(context, AonwHudSideAction.save),
        left: AonwHudSideMenuLayout.actionLeft(context, AonwHudSideAction.save),
        child: MapGamepadRegion(
          section: MapHudSection.globalActions,
          child: _SaveAction(
            localSave: localSave,
            localAiTurn: localAiTurn,
            localHandoff: localHandoff,
            onSave: controller.saveLocalGame,
          ),
        ),
      ),
    Positioned(
      top: AonwHudSideMenuLayout.actionTop(context, AonwHudSideAction.mapMode),
      left: AonwHudSideMenuLayout.actionLeft(
        context,
        AonwHudSideAction.mapMode,
      ),
      child: MapGamepadRegion(
        section: MapHudSection.globalActions,
        child: MapViewModeToggle(
          value: interaction.viewMode.effectiveFor(
            hasReference: scene.reference.pages.isNotEmpty,
          ),
          allowGraphicMode: scene.reference.pages.isNotEmpty,
          onChanged: controller.setMapViewMode,
        ),
      ),
    ),
  ];

  List<Widget> _separators(BuildContext context) => [
    Positioned(
      top:
          AonwHudSideMenuLayout.top(context) +
          (AonwHudFrame.verticalRail(context)
              ? 48
              : AonwHudSideMenuLayout.extent + AonwHudSideMenuLayout.itemGap),
      left: AonwHudSideMenuLayout.left(context),
      child: const AonwHudSideMenuSeparator(),
    ),
    if (AonwHudFrame.verticalRail(context))
      Positioned(
        top:
            AonwHudSideMenuLayout.actionTop(
              context,
              AonwHudSideAction.objectives,
            ) +
            48,
        left: AonwHudSideMenuLayout.left(context),
        child: const AonwHudSideMenuSeparator(),
      ),
  ];

  List<Widget> _featureOverlays() => [
    Positioned.fill(
      key: const ValueKey('map-hud-panels-layer'),
      child: MapGamepadRegion(
        section: MapHudSection.globalActions,
        child: MapHudPanels(
          onFocus: flameGame.mapCamera.centerOnHex,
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
