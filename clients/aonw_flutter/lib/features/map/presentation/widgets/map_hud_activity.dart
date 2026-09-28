part of 'map_hud_panels.dart';

extension _MapHudActivity on _MapHudPanelsState {
  Widget _notifications(_MapHudPanel? panel, bool locked) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final short = size.height < 520 && size.width > size.height;
      return SafeArea(
        top: false,
        left: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AonwHudSideMenuLayout.panelLeft(context),
            MediaQuery.paddingOf(context).top + (short ? 128 : 70),
            playerRailWidth(
                  size,
                  online:
                      widget.controller.networkConnection.phase !=
                      NetworkGameConnectionPhase.inactive,
                ) +
                12,
            0,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 440,
                maxHeight: size.height * .3,
              ),
              child: ActivityNotificationHost(
                session:
                    widget.controller.clientSessionIdentity?.instance ??
                    widget.controller,
                player: widget.scene.player,
                enabled: !widget.controller.readOnly,
                blocked: locked || panel != null || _notificationBlocked(short),
                readLatest: widget.controller.latestActivityForNotifications,
                onHistory: () {
                  _activityCategory = null;
                  _setActivityOpen(true);
                },
                onFocus: widget.onFocus,
              ),
            ),
          ),
        ),
      );
    },
  );

  bool _notificationBlocked(bool short) {
    final state = widget.controller.state;
    if (state is! GameSessionReady) return true;
    return _notificationSessionBlocked(state) ||
        _productionOpen ||
        _workerActionsOpen ||
        (short && state.interaction.selected != null);
  }

  bool _notificationSessionBlocked(GameSessionReady state) =>
      state.localHandoff.blocksGameplay ||
      state.localAiTurn.blocksGameplay ||
      state.localSave.inFlight ||
      state.turnAction.inFlight ||
      widget.controller.networkConnection.blocksGameplay;

  Widget _activity(_MapHudPanel? panel, bool locked) => ActivityOverlay(
    open: panel == _MapHudPanel.activity,
    state: switch (widget.controller.state) {
      GameSessionReady(:final activity) => activity,
      _ => null,
    },
    playerNames: {
      for (final player in widget.scene.player.participants)
        player.id: player.name,
    },
    onOpenChanged: locked ? null : _setActivityOpen,
    onCategory: (category) {
      _activityCategory = category;
      widget.controller.inspectActivity(category: category);
    },
    onEarlier: () => widget.controller.inspectActivity(
      category: _activityCategory,
      earlier: true,
    ),
    onRetry: () {
      final state = widget.controller.state;
      widget.controller.inspectActivity(
        category: _activityCategory,
        earlier: state is GameSessionReady && state.activity?.history != null,
      );
    },
    onFocus: (coordinate) {
      _setActivityOpen(false);
      widget.onFocus(coordinate);
    },
  );

  void _setActivityOpen(bool open) {
    if (_panelsLocked) return;
    _leaveEmpire();
    _leaveDiplomacyInspections();
    _changeOpenPanel(open ? _MapHudPanel.activity : null);
    if (open) {
      widget.controller.inspectActivity(category: _activityCategory);
    } else {
      widget.controller.closeActivity();
    }
    context.playGameSound(
      open ? GameSoundCue.uiPanelOpen : GameSoundCue.uiPanelClose,
    );
  }

  void _leaveActivity() {
    if (_openPanel == _MapHudPanel.activity) widget.controller.closeActivity();
  }

  void _clearHiddenActivity() {
    if (_openPanel != _MapHudPanel.activity) return;
    final controller = widget.controller;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(controller, widget.controller) &&
          _openPanel != _MapHudPanel.activity) {
        controller.closeActivity();
      }
    });
  }

  void _refreshActivityAfter(MapHudPanels oldWidget, bool sceneChanged) {
    if (sceneChanged) _activityCategory = null;
    if (_openPanel == _MapHudPanel.activity &&
        !sceneChanged &&
        !widget.blocked &&
        _stamp(oldWidget.scene.player.stamp) !=
            _stamp(widget.scene.player.stamp)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _effectivePanel == _MapHudPanel.activity) {
          widget.controller.inspectActivity(category: _activityCategory);
        }
      });
    }
  }
}
