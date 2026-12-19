part of 'map_screen.dart';

extension _ReadyMapOptions on _ReadyMap {
  bool get _hasOptionsMenu =>
      !controller.readOnly && onReturnToMenu != null && onOpenSettings != null;

  bool get _canSave =>
      !controller.readOnly &&
      controller.networkConnection.phase == NetworkGameConnectionPhase.inactive;

  Widget _settingsButton(
    BuildContext context,
    VoidCallback? onPressed, {
    bool active = false,
  }) => Positioned(
    top: AonwHudSideMenuLayout.top(context),
    left: AonwHudSideMenuLayout.left(context),
    child: MapGamepadRegion(
      section: MapHudSection.menu,
      child: FirstTurnGuideTarget(
        anchor: FirstTurnGuideAnchor.menu,
        child: AonwHudIconButton(
          key: const ValueKey('open-settings'),
          tooltip: context.aonwL10n.openSettings,
          active: active,
          onPressed: onPressed,
          icon: const MapOptionsGlyph(),
        ),
      ),
    ),
  );

  Widget _viewMode() => MapViewModeToggle(
    value: interaction.viewMode.effectiveFor(
      hasReference: scene.reference.pages.isNotEmpty,
    ),
    allowGraphicMode: scene.reference.pages.isNotEmpty,
    onChanged: controller.setMapViewMode,
  );

  Widget _save({bool labeled = false}) => _SaveAction(
    localSave: localSave,
    localAiTurn: localAiTurn,
    localHandoff: localHandoff,
    onSave: controller.saveLocalGame,
    labeled: labeled,
  );

  Widget _options({
    required bool open,
    required VoidCallback? onToggle,
    required VoidCallback onDiplomacy,
  }) => Builder(
    builder: (context) => Stack(
      fit: StackFit.expand,
      children: [
        if (open)
          ModalBarrier(
            color: Colors.transparent,
            onDismiss: onToggle,
            semanticsLabel: MaterialLocalizations.of(
              context,
            ).modalBarrierDismissLabel,
          ),
        _settingsButton(context, onToggle, active: open),
        if (open && onToggle != null)
          MapQuickOptions(
            viewMode: _viewMode(),
            saveAction: _canSave ? _save(labeled: true) : null,
            onClose: onToggle,
            onDiplomacy: onDiplomacy,
            onOpenSettings: () {
              onToggle();
              onOpenSettings!();
            },
          ),
      ],
    ),
  );

  List<Widget> _mapActions(BuildContext context) => [
    ..._separators(context),
    if (!_hasOptionsMenu) ...[
      if (onOpenSettings case final open?) _settingsButton(context, open),
      if (_canSave) _standalone(context, AonwHudSideAction.save, _save()),
      _standalone(context, AonwHudSideAction.mapMode, _viewMode()),
    ],
  ];

  Widget _standalone(
    BuildContext context,
    AonwHudSideAction action,
    Widget child,
  ) => Positioned(
    top: AonwHudSideMenuLayout.actionTop(context, action),
    left: AonwHudSideMenuLayout.actionLeft(context, action),
    child: MapGamepadRegion(section: MapHudSection.globalActions, child: child),
  );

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
}
