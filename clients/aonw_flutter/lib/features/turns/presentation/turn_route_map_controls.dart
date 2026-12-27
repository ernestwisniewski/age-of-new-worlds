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
      final preview = projectRouteReview(
        widget.scene,
        risk,
        choice,
        secondary: _secondary,
      );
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
    final other = _secondary;
    bool current() =>
        mounted &&
        identical(widget.mapPreview, preview) &&
        identical(choice, _choice) &&
        identical(other, _secondary);
    void show(TurnRouteAlternative first, TurnRouteAlternative? second) {
      if (!current()) return;
      final projection = projectRouteReview(
        widget.scene,
        risk,
        first,
        secondary: second,
      );
      if (projection == null) return;
      _choose(first, secondary: second);
      widget.onPreview(projection);
    }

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
      onSimulate: (turn) {
        if (current()) widget.onPreview(preview.simulate(turn));
      },
      onFocus: (turn, secondary) {
        if (current()) {
          widget.onPreview(preview.focus(turn, secondary: secondary));
        }
      },
      onAdd: other == null && _ranked.length > 1
          ? () => show(choice, _nextRoute(choice, 1))
          : null,
      comparison: other == null
          ? null
          : (
              plan: other,
              number: offer.alternatives.indexOf(other) + 1,
              swap: () => show(other, choice),
              remove: () => show(choice, null),
            ),
      onCycle: _ranked.length <= (other == null ? 1 : 2)
          ? null
          : (step) {
              if (other == null) {
                show(_nextRoute(choice, step), null);
              } else {
                show(choice, _nextRoute(other, step, skip: choice));
              }
            },
    );
  }

  // The confirmation target stays fixed while browsing a second route.
  TurnRouteAlternative _nextRoute(
    TurnRouteAlternative from,
    int step, {
    TurnRouteAlternative? skip,
  }) {
    final index = _ranked.indexOf(from) + step;
    final next = _ranked[index % _ranked.length];
    return next == skip ? _ranked[(index + step) % _ranked.length] : next;
  }
}
