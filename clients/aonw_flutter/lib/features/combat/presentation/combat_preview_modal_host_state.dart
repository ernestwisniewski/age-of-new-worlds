part of 'combat_preview_modal_host.dart';

final class _CombatPreviewModalHostState extends State<CombatPreviewModalHost> {
  final _portal = OverlayPortalController();
  Object? _acceptedKey;

  Object? get _requestKey {
    final state = widget.state;
    final preview = state?.preview;
    if (state == null || preview == null) {
      return null;
    }
    if (!_matchingPreview(state, preview) ||
        !combatPreviewIsCurrent(preview, widget.player)) {
      return null;
    }
    return (
      widget.player.actorPlayerId,
      preview.stamp.revision,
      preview.stamp.stateDigest,
      preview.stamp.mapHash,
      preview.stamp.rulesetHash,
      preview.attackerUnitId,
      preview.defenderCoordinate,
      preview.target.kind,
      preview.target.id,
      state.correlationId,
    );
  }

  bool _matchingPreview(CombatState state, CombatPreviewView preview) =>
      !state.loading &&
      !state.commandPending &&
      state.lastExecution == null &&
      state.attackerUnitId == preview.attackerUnitId &&
      state.defenderCoordinate == preview.defenderCoordinate;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(CombatPreviewModalHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final key = _requestKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || key != _requestKey) {
        return;
      }
      if (key == null || key == _acceptedKey) {
        _portal.hide();
      } else {
        _portal.show();
      }
    });
  }

  // The dialog keeps its scroll position as the city choice changes. A
  // confirmation must still refer to the action that its button advertised.
  void _confirm(Object expectedKey, CityConquestActionView choice) {
    if (!mounted || widget.state?.cityConquestAction != choice) {
      return;
    }
    final key = _requestKey;
    if (key != expectedKey || key == _acceptedKey || !widget.enabled) return;
    _acceptedKey = key;
    _portal.hide();
    widget.onConfirm();
  }

  void _cancel(Object expectedKey) {
    if (!mounted) {
      return;
    }
    final key = _requestKey;
    if (key != expectedKey || key == _acceptedKey || !widget.canCancel) {
      return;
    }
    _acceptedKey = key;
    _portal.hide();
    widget.onCancel();
  }

  void _cityConquest(Object expectedKey, CityConquestActionView action) {
    if (!mounted) {
      return;
    }
    final key = _requestKey;
    if (key != expectedKey || key == _acceptedKey || !widget.enabled) {
      return;
    }
    widget.onCityConquestAction(action);
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: _portal,
    overlayChildBuilder: (context) {
      final state = widget.state;
      final key = _requestKey;
      if (state == null || key == null) {
        return const SizedBox.shrink();
      }
      return SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: ModalBarrier(
                dismissible: false,
                color: Colors.black.withAlpha(145),
              ),
            ),
            Positioned.fill(
              child: CombatPreviewDialog(
                key: ValueKey(key),
                state: state,
                player: widget.player,
                map: widget.map,
                enabled: widget.enabled && key != _acceptedKey,
                canCancel: widget.canCancel && key != _acceptedKey,
                onConfirm: () => _confirm(key, state.cityConquestAction),
                onCancel: () => _cancel(key),
                onCityConquestAction: (action) => _cityConquest(key, action),
              ),
            ),
          ],
        ),
      );
    },
    child: widget.child,
  );
}
