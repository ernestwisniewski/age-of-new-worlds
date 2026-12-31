import '../../artifacts/application/artifact_state.dart';
import '../../cities/application/city_state.dart';
import '../../combat/application/combat_state.dart';
import '../../logistics/application/unit_logistics_state.dart';
import '../../production/application/production_state.dart';
import '../../unit_actions/application/action_deck_state.dart';
import '../../unit_actions/read_model/unit_action_options_view.dart';
import '../../workers/application/worker_state.dart';
import '../read_model/map_view.dart';
import '../read_model/map_view_mode.dart';
import '../read_model/movement_view.dart';
import '../read_model/player_map_view.dart';
import '../read_model/visible_hostile_threats.dart';
import 'attack_selection_intent.dart';

enum MapMovementFailureViewCode {
  requestFailed,
  responseIncompatible,
  sessionUnavailable,
  moveRejected,
}

final class MapMovementFailure {
  const MapMovementFailure(this.code) : rejectionCode = null;

  const MapMovementFailure.rejected(this.rejectionCode)
    : code = MapMovementFailureViewCode.moveRejected;

  final MapMovementFailureViewCode code;
  final CommandRejectionCodeView? rejectionCode;
}

/// How the current route was requested. Manual previews have no suggestion.
enum MoveSuggestion { withdrawal, supplyRecovery }

final class MapInteractionState {
  const MapInteractionState({
    this.selected,
    this.selectedUnitId,
    this.reachable,
    this.route,
    MoveSuggestion? suggestion,
    this.movementPending = false,
    this.moveTargeting = false,
    this.researchFocused = false,
    this.movementError,
    this.lastMovementExecution,
    this.actionDeck,
    this.unitLogistics,
    this.combat,
    this.attackTargeting,
    this.city,
    this.worker,
    this.production,
    this.artifact,
    this.viewMode = MapViewMode.graphic,
  }) : _suggestion = suggestion;

  final MapHexCoordinate? selected;
  final String? selectedUnitId;
  final ReachableView? reachable;
  final RoutePlanView? route;
  final MoveSuggestion? _suggestion;
  final bool movementPending;
  final bool moveTargeting;
  final bool researchFocused;
  final MapMovementFailure? movementError;
  final MoveUnitExecutionView? lastMovementExecution;
  final ActionDeckViewState? actionDeck;
  final UnitLogisticsState? unitLogistics;
  final CombatState? combat;
  final AttackSelectionIntent? attackTargeting;
  final CityState? city;
  final WorkerState? worker;
  final ProductionState? production;
  final ArtifactState? artifact;
  final MapViewMode viewMode;

  bool get withdrawalSuggested =>
      _suggestion == MoveSuggestion.withdrawal && _matchesSuggestion;

  bool get returningToSupply =>
      _suggestion == MoveSuggestion.supplyRecovery && _matchesSuggestion;

  bool get _matchesSuggestion =>
      moveTargeting &&
      route != null &&
      movementError == null &&
      route!.target == selected &&
      route!.unitId == selectedUnitId;

  bool hasOtherTargetingMode(PlayerMapView player) =>
      city?.founderUnitId != null ||
      city?.managementMode != null ||
      worker?.actionsOpen == true ||
      (combat != null && combat!.lastExecution == null) ||
      attackTargeting != null ||
      unitLogistics?.merchantSelection != null ||
      player.pendingAction != null;

  /// A failed preview stays in the selection for cancellation and replanning.
  /// Only the current preview can supply a path, cost or command target.
  RoutePlanView? currentRouteFor(PlayerMapView player) {
    final preview = route;
    if (preview == null ||
        !moveTargeting ||
        hasOtherTargetingMode(player) ||
        movementError != null ||
        preview.unitId != selectedUnitId ||
        preview.target != selected ||
        !preview.stamp.matches(player.stamp) ||
        player.controlledUnitById(preview.unitId) == null) {
      return null;
    }
    return preview;
  }

  bool get selectionCommandPending => [
    movementPending,
    actionDeck?.commandPending,
    unitLogistics?.commandPending,
    worker?.commandPending,
    city?.commandPending,
    production?.commandPending,
    artifact?.commandPending,
  ].contains(true);

  bool get selectionCommandsReady =>
      !selectionCommandPending && actionDeck?.loading != true;

  bool get hasExclusiveOrder =>
      actionDeck?.loading != true && actionDeck?.options?.activeOrder != null;

  MapInteractionState copyWith({
    MapHexCoordinate? selected,
    bool clearSelected = false,
    String? selectedUnitId,
    bool clearSelectedUnit = false,
    ReachableView? reachable,
    bool clearReachable = false,
    RoutePlanView? route,
    bool clearRoute = false,
    MoveSuggestion? suggestion,
    bool? movementPending,
    bool? moveTargeting,
    bool? researchFocused,
    MapMovementFailure? movementError,
    bool clearMovementError = false,
    MoveUnitExecutionView? lastMovementExecution,
    ActionDeckViewState? actionDeck,
    bool clearActionDeck = false,
    UnitLogisticsState? unitLogistics,
    bool clearUnitLogistics = false,
    CombatState? combat,
    bool clearCombat = false,
    AttackSelectionIntent? attackTargeting,
    bool clearAttackTargeting = false,
    CityState? city,
    bool clearCity = false,
    WorkerState? worker,
    bool clearWorker = false,
    ProductionState? production,
    bool clearProduction = false,
    ArtifactState? artifact,
    bool clearArtifact = false,
    MapViewMode? viewMode,
  }) => MapInteractionState(
    selected: _replaceNullable(this.selected, selected, clearSelected),
    selectedUnitId: _nextUnitId(selectedUnitId, clearSelectedUnit),
    reachable: _replaceNullable(this.reachable, reachable, clearReachable),
    route: _replaceNullable(this.route, route, clearRoute),
    suggestion: _nextSuggestion(route, suggestion, clearRoute),
    movementPending: movementPending ?? this.movementPending,
    researchFocused: researchFocused ?? this.researchFocused,
    moveTargeting: clearSelectedUnit || clearReachable
        ? false
        : moveTargeting ?? this.moveTargeting,
    movementError: _nextMovementError(movementError, clearMovementError),
    lastMovementExecution: lastMovementExecution ?? this.lastMovementExecution,
    actionDeck: _replaceNullable(this.actionDeck, actionDeck, clearActionDeck),
    unitLogistics: clearUnitLogistics
        ? null
        : unitLogistics ?? this.unitLogistics,
    combat: _replaceNullable(this.combat, combat, clearCombat),
    attackTargeting: clearSelectedUnit || clearAttackTargeting
        ? null
        : attackTargeting ?? (clearCombat ? null : this.attackTargeting),
    city: _replaceNullable(this.city, city, clearCity),
    worker: _replaceNullable(this.worker, worker, clearWorker),
    production: _replaceNullable(this.production, production, clearProduction),
    artifact: _replaceNullable(this.artifact, artifact, clearArtifact),
    viewMode: viewMode ?? this.viewMode,
  );

  String? _nextUnitId(String? unit, bool clear) =>
      clear ? null : unit ?? selectedUnitId;

  MapMovementFailure? _nextMovementError(
    MapMovementFailure? replacement,
    bool clear,
  ) => clear ? null : replacement ?? movementError;

  // Only edits that retain the route also retain its intent. Replacing it
  // with a manual preview of the same destination must drop the guard.
  MoveSuggestion? _nextSuggestion(
    RoutePlanView? next,
    MoveSuggestion? suggestion,
    bool clear,
  ) => clear
      ? null
      : next == null
      ? _suggestion
      : suggestion;
}

T? _replaceNullable<T>(T? current, T? replacement, bool clear) =>
    clear ? null : replacement ?? current;

/// Only the current owner can preview the suggestion attached to this selection.
extension SupplyRecoverySelection on MapInteractionState {
  ArmySupplyRecoveryView? supplyRecoveryFor(PlayerMapView player) {
    final options = actionDeck?.options;
    final plan = options?.supplyMap?.recovery;
    if (options == null ||
        plan == null ||
        !_matchesSelection(player, options)) {
      return null;
    }
    final unit = player.controlledUnitById(options.unitId);
    if (unit == null ||
        unit.hasArmySupply ||
        unit.coordinate != plan.path.first ||
        !_canReturn(unit, options, player)) {
      return null;
    }
    final danger = visibleHostileThreats(player);
    if (plan.path.skip(1).any(danger.contains)) return null;
    return plan;
  }

  bool _matchesSelection(PlayerMapView player, UnitActionOptionsView options) =>
      actionDeck?.queryFailure == null &&
      actionDeck?.unitId == selectedUnitId &&
      options.unitId == selectedUnitId &&
      options.stamp.matches(player.stamp) &&
      options.supply != null &&
      options.supply?.source == null &&
      options.movementUnitsPerPoint > 0;

  bool _canReturn(
    VisibleUnitView unit,
    UnitActionOptionsView options,
    PlayerMapView player,
  ) =>
      selectionCommandsReady &&
      movementError == null &&
      !researchFocused &&
      !hasOtherTargetingMode(player) &&
      !options.isTurnSkipped &&
      options.queuedMove == null &&
      unit.queuedTarget == null &&
      unit.merchantRoute == null &&
      options.activeOrders.every(
        (order) => switch (order.kind) {
          ActiveUnitOrderKindView.healing ||
          ActiveUnitOrderKindView.fortification => true,
          _ => false,
        },
      );
}

extension SupplyRecoveryMatch on ArmySupplyRecoveryView {
  bool matchesRoute(RoutePlanView route) {
    if (route.destination != target ||
        route.target != target ||
        estimatedTurns != route.estimatedTurns ||
        totalCostUnits != route.totalCostUnits ||
        path.length != route.steps.length) {
      return false;
    }
    for (final (index, hex) in path.indexed) {
      if (hex != route.steps[index].coordinate) return false;
    }
    return true;
  }
}
