part of 'map_screen.dart';

extension _ReadyMapOptions on _ReadyMap {
  bool get _hasOptionsMenu => !controller.readOnly && onReturnToMenu != null;

  bool get _canSave =>
      !controller.readOnly &&
      controller.networkConnection.phase == NetworkGameConnectionPhase.inactive;

  Widget _settingsButton(BuildContext context, VoidCallback onPressed) =>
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

  Widget _options(VoidCallback onClose, VoidCallback onDiplomacy) =>
      Positioned.fill(
        child: Builder(
          builder: (context) => Stack(
            fit: StackFit.expand,
            children: [
              ModalBarrier(
                color: Colors.transparent,
                onDismiss: onClose,
                semanticsLabel: MaterialLocalizations.of(
                  context,
                ).modalBarrierDismissLabel,
              ),
              MapQuickOptions(
                viewMode: _viewMode(),
                saveAction: _canSave ? _save(labeled: true) : null,
                onClose: onClose,
                onDiplomacy: onDiplomacy,
                onOpenSettings: onOpenSettings == null
                    ? null
                    : () {
                        onClose();
                        onOpenSettings!();
                      },
                onExit: _canExit
                    ? () {
                        onClose();
                        _confirmExit(context);
                      }
                    : null,
              ),
            ],
          ),
        ),
      );

  List<Widget> _mapActions(BuildContext context) => [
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
}
