part of 'map_coordinator.dart';

/// Only a live probe can issue an offer. The immutable plans are the exact
/// objects shown in the comparison, including the path and its turn schedule.
final class RouteChangeOptions {
  RouteChangeOptions._(
    this._expected,
    this._generation,
    this._scope,
    this.logistics,
    List<RoutePlanView> routes,
  ) : routes = List.unmodifiable(routes);

  final GameSessionReady _expected;
  final int _generation;
  final Object _scope;
  final UnitLogisticsOptionsView logistics;
  final List<RoutePlanView> routes;
}

extension MapCoordinatorRouteChange on MapCoordinator {
  Future<RouteChangeOptions?> probeRouteChange(
    GameSessionReady expected,
    String unitId,
    List<MapHexCoordinate> targets,
    bool Function() active,
  ) async {
    if (!active() || _routeChangeState(expected) == null) return null;
    final unit = expected.recipient.controlledUnitById(unitId);
    if (unit == null || !_hasReplaceableRoute(expected, unit)) return null;

    final generation = ++_interactionGeneration;
    final scope = _unitActionOptionsScope();
    GameSessionReady? current() {
      if (!active() ||
          generation != _interactionGeneration ||
          scope != _unitActionOptionsScope()) {
        return null;
      }
      return _routeChangeState(expected);
    }

    final candidates = _merchantOrder(unit)
        ? <MapHexCoordinate>{}
        : _routeCandidates(expected, targets);
    final logistics = await _probeRouteLogistics(expected, unitId, current);
    if (logistics == null || current() == null) return null;
    final routes = await _probeRoutePlans(expected, unit, candidates, current);
    if (routes == null || current() == null) return null;
    return RouteChangeOptions._(expected, generation, scope, logistics, routes);
  }

  Future<List<RoutePlanView>?> _probeRoutePlans(
    GameSessionReady expected,
    VisibleUnitView unit,
    Set<MapHexCoordinate> targets,
    GameSessionReady? Function() current,
  ) async {
    final routes = <RoutePlanView>[];
    for (final target in targets) {
      final completion = await _movement.probeRoutePlan(
        expectedRevision: expected.recipient.stamp.revision,
        unitId: unit.id,
        target: target,
      );
      final state = current();
      if (state == null || !_validProbe(state, completion, target, unit)) {
        return null;
      }
      final route = completion.result;
      if (route != null && _visibleRoute(state, route)) routes.add(route);
    }
    return routes;
  }

  GameSessionReady? _routeChangeState(GameSessionReady expected) {
    final current = _routeProbeState(expected);
    if (current == null ||
        current.interaction.researchFocused ||
        _otherTargetingMode(current)) {
      return null;
    }
    return current;
  }

  Future<UnitLogisticsOptionsView?> _probeRouteLogistics(
    GameSessionReady expected,
    String unitId,
    GameSessionReady? Function() current,
  ) async {
    final stamp = expected.recipient.stamp;
    try {
      final options = await _capabilities.logistics.unitLogisticsOptions(
        expectedRevision: stamp.revision,
        unitId: unitId,
      );
      if (!options.stamp.matches(stamp) ||
          options.unitId != unitId ||
          options.movementUnitsPerPoint <= 0) {
        return null;
      }
      return options;
    } on UnitLogisticsSessionException catch (error, stackTrace) {
      final player = error.resyncedPlayer;
      final state = current();
      if (player != null &&
          state != null &&
          _routeResyncMatches(expected, player)) {
        _setState(state.withRecipient(player));
      }
      if (error.diagnosticCause != null) {
        _diagnosticReporter(
          error.code,
          error.diagnosticCause!,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
    } on Object catch (error, stackTrace) {
      _diagnosticReporter(
        'unexpected_route_logistics_failure',
        error,
        stackTrace,
      );
    }
    return null;
  }

  Future<bool> confirmRouteChange(
    RouteChangeOptions options, {
    RoutePlanView? route,
    String? cityId,
  }) async {
    final current = _routeChangeState(options._expected);
    if (current == null ||
        options._scope != _unitActionOptionsScope() ||
        options._generation != _interactionGeneration) {
      return false;
    }
    final unit = current.recipient.controlledUnitById(
      options.logistics.unitId,
    )!;
    final selection = MapInteractionState(
      viewMode: current.interaction.viewMode,
      selected: unit.coordinate,
      selectedUnitId: unit.id,
      actionDeck: ActionDeckViewState(unitId: unit.id),
      unitLogistics: UnitLogisticsState(
        unitId: unit.id,
        options: options.logistics,
      ),
    );
    if (cityId != null) {
      if (route != null || !_merchantOrder(unit)) return false;
      return _changeMerchantRoute(current, unit, cityId, selection);
    }
    if (route == null || !options.routes.contains(route)) return false;
    return _dispatchMove(current.withInteraction(selection), route);
  }

  Future<bool> _changeMerchantRoute(
    GameSessionReady current,
    VisibleUnitView unit,
    String cityId,
    MapInteractionState selection,
  ) async {
    final city = current.recipient.controlledCityById(cityId);
    if (city == null ||
        !_unitVisibleAt(current, city.center) ||
        city.center == unit.coordinate ||
        city.center == (unit.merchantRoute ?? unit.queuedRoute)!.target ||
        cityId == unit.merchantRouteDestinationCityId) {
      return false;
    }
    // The logistics workflow checks availability and destination membership
    // before publishing the new selection together with the pending command.
    final action = unit.merchantRoute != null
        ? AssignMerchantRouteActionView(
            unitId: unit.id,
            destinationCityId: cityId,
          )
        : MoveMerchantToCityActionView(
            unitId: unit.id,
            destinationCityId: cityId,
          );
    _interactionGeneration += 1;
    return _logistics.executeAndWait(
      action: action,
      initialSelection: selection,
      readScope: _unitActionOptionsScope,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
  }
}

bool _routeResyncMatches(GameSessionReady expected, PlayerMapView player) =>
    player.actorPlayerId == expected.recipient.actorPlayerId &&
    player.stamp.revision >= expected.recipient.stamp.revision &&
    player.stamp.mapHash == expected.recipient.stamp.mapHash &&
    player.stamp.rulesetHash == expected.recipient.stamp.rulesetHash;

bool _merchantOrder(VisibleUnitView unit) =>
    unit.kind == VisibleUnitKind.merchant || unit.merchantRoute != null;

bool _hasReplaceableRoute(GameSessionReady state, VisibleUnitView unit) =>
    (unit.queuedRoute != null || unit.merchantRoute != null) &&
    unit.posture == VisibleUnitPosture.active &&
    unit.workerJob == null &&
    unit.workerAssignment == null &&
    unit.cityFoundingRemainingTurns == null &&
    unit.excavatingArtifactId == null &&
    state.recipient.fog.visibilityAt(unit.coordinate) ==
        MapFogVisibilityView.visible;
