part of 'map_hud_panels.dart';

extension _MapHudActivity on _MapHudPanelsState {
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
