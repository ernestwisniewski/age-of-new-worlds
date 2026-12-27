part of 'turn_route_risk_dialog.dart';

extension _RouteMapControls on _TurnRouteRiskDialogState {
  Widget _mapButton(
    AonwLocalizations l10n,
    TurnRouteRisk risk,
    TurnRouteAlternative choice,
  ) {
    const key = ValueKey('turn-route-show-map');
    void open() {
      if (!mounted ||
          !identical(choice, _choice) ||
          widget.mapPreview != null) {
        return;
      }
      final preview = projectRouteReview(widget.scene, risk, choice);
      if (preview != null) widget.onPreview(preview);
    }

    final media = MediaQuery.sizeOf(context);
    if (media.width < 525 || MediaQuery.textScalerOf(context).scale(12) > 13) {
      return IconButton(
        key: key,
        tooltip: l10n.routeShowMap,
        onPressed: open,
        icon: const Icon(Icons.map_outlined, color: AonwColorTokens.brandLight),
      );
    }
    return AonwButton(
      key: key,
      label: l10n.routeShowMap,
      variant: AonwButtonVariant.secondary,
      icon: const Icon(Icons.map_outlined, size: 18),
      onPressed: open,
    );
  }

  Widget _mapOverlay(
    AonwLocalizations l10n,
    TurnRouteRisk risk,
    MapRouteReview preview,
  ) {
    final offer = _offer!;
    final choice = _choice!;
    bool current() => mounted && identical(widget.mapPreview, preview);
    return TurnRouteMapOverlay(
      key: const ValueKey('turn-route-map'),
      preview: preview,
      plan: choice,
      number: offer.alternatives.indexOf(choice) + 1,
      unitName: EmpireUnitRow.displayName(l10n, risk.unit),
      unitsPerPoint: offer.unitsPerPoint,
      confirm: _confirmButton(l10n, offer, choice),
      onCompare: () {
        if (current()) widget.onPreview(null);
      },
      onFrame: widget.onFrame,
      onFocus: (turn) {
        if (current()) widget.onPreview(preview.focus(turn));
      },
      onCycle: _ranked.length < 2
          ? null
          : (step) {
              if (!current()) return;
              final next =
                  _ranked[(_ranked.indexOf(choice) + step) % _ranked.length];
              final projection = projectRouteReview(widget.scene, risk, next);
              if (projection == null) return;
              _choose(next);
              widget.onPreview(projection);
            },
    );
  }
}
