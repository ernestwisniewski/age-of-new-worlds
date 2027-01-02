part of 'map_hud_panels.dart';

extension _MapHudFuel on _MapHudPanelsState {
  FuelActions? _fuelActions(PlayerMapView source) {
    if (!_canVisitFuel(source)) return null;
    final inventory = source.economy.strategicResourceInventory;
    if (!inventory.balances.any((row) => row.hasFuelWarning)) return null;
    final hex = _idleOil(source);
    final partner = _oilContact(source);
    if (hex == null && partner == null) return null;
    return (
      inspectDeposit: hex == null ? null : () => _visitDeposit(source, hex),
      negotiateImport: partner == null
          ? null
          : () => _visitOilTrade(source, partner),
    );
  }

  bool _canVisitFuel(PlayerMapView source) {
    if (!mounted ||
        _panelsLocked ||
        _effectivePanel != _MapHudPanel.resources) {
      return false;
    }
    final current = widget.controller.state;
    return current is GameSessionReady &&
        identical(source, current.recipient) &&
        identical(source, widget.scene.player) &&
        widget.controller.canFollowEmpireAdvice;
  }

  MapHexCoordinate? _idleOil(PlayerMapView source) {
    MapHexCoordinate? undeveloped;
    for (final deposit in source.economy.strategicResourceInventory.deposits) {
      if (deposit.resource != MapResource.oil ||
          deposit.amountPerTurn != null) {
        continue;
      }
      final hex = deposit.coordinate;
      if (!_canInspectOil(source, deposit.cityId, hex)) continue;
      // Repairing a well costs no build charge. Prefer it over new work.
      if (deposit.improvement == FieldImprovementKind.oilWell &&
          source.hasDamagedImprovement(deposit)) {
        return hex;
      }
      if (deposit.improvement == null &&
          source.fieldImprovementAt(hex) == null) {
        undeveloped ??= hex;
      }
    }
    return undeveloped;
  }

  bool _canInspectOil(
    PlayerMapView source,
    String cityId,
    MapHexCoordinate hex,
  ) {
    final city = source.controlledCityById(cityId);
    return city != null &&
        city.center != hex &&
        city.visibleControlledHexes.contains(hex) &&
        source.fog.visibilityAt(hex) == MapFogVisibilityView.visible;
  }

  // This is a known contact, not a promise that its current offers include oil.
  String? _oilContact(PlayerMapView source) {
    for (final relation in source.diplomacy.relations) {
      final id = relation.counterpartPlayerId;
      if (id != source.actorPlayerId &&
          relation.status != DiplomaticRelationStatusView.war &&
          source.participants.any((other) => other.id == id)) {
        return id;
      }
    }
    return null;
  }

  void _visitDeposit(PlayerMapView source, MapHexCoordinate hex) {
    if (!_canVisitFuel(source) || _idleOil(source) != hex) return;
    _setResource(null);
    // A normal map tap could confirm an existing move preview.
    widget.onFocus(hex);
    widget.controller.inspectHex(hex);
  }

  void _visitOilTrade(PlayerMapView source, String id) {
    if (!_canVisitFuel(source) || _oilContact(source) != id) return;
    _openPlayerDiplomacy(id, trade: true, purchase: MapResource.oil);
  }
}
