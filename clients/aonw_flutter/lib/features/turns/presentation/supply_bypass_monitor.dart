import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../workers/read_model/worker_view.dart';
import '../read_model/recipient_turn_view.dart';

/// One owner's assessment at the start of a playable turn. A failed check
/// must not be presented as a safe route or a reason to cancel an order.
final class BypassAlert {
  const BypassAlert(
    this.worker, {
    this.review,
    this.alternative,
    this.interrupted = false,
    this.checkFailed = false,
  });

  final VisibleUnitView worker;
  final BypassReviewView? review;
  final RoadPlanView? alternative;
  final bool interrupted;
  final bool checkFailed;

  BypassStopView? get stop => interrupted ? worker.bypassStop : null;
  bool get resumesTarget =>
      stop != null && alternative?.bypass == stop!.endpoint;
  String get reason =>
      interrupted ? 'interrupted' : review?.reason.name ?? 'unverified';
}

typedef _Orders = Map<String, List<MapHexCoordinate>>;

final class _TurnOrders {
  _TurnOrders(this.turn, _Orders previous) : missing = Map.of(previous);

  final int turn;
  final _Orders missing;
  final _Orders current = {};
  final stops = <String>{};
  final reportedStops = <String>{};
  bool reviewed = false;

  void update(PlayerMapView player) {
    current.clear();
    stops.clear();
    for (final unit in player.units) {
      if (unit.ownerPlayerId != player.actorPlayerId) continue;
      if (unit.workerJob case RoadConstructionJobView(
        bypass: != null,
        :final path,
      )) {
        current[unit.id] = path;
        // A subsequent manual cancellation is not a turn interruption.
        missing.remove(unit.id);
      } else if (unit.bypassStop != null &&
          player.visibleBypassStop(unit) != null) {
        stops.add(unit.id);
      }
    }
  }

  Set<String> pending(Set<String>? resume) => {
    ...stops.difference(reportedStops),
    if (resume != null) ...stops.where(resume.contains),
    if (resume != null)
      ...current.keys.where(resume.contains)
    else if (!reviewed)
      ...current.keys,
  };
}

/// Reporting orders carry their own stop through save and reconnect.
/// Preserve the old two-snapshot check for orders without a report.
final class SupplyBypassMonitor {
  Object? _session;
  final _actors = <String, _TurnOrders>{};
  PlayerMapView? _lastSnapshot;

  void observe(PlayerMapView player, {required Object session}) {
    if (!identical(_session, session)) {
      _session = session;
      _actors.clear();
      _lastSnapshot = null;
    }
    if (identical(_lastSnapshot, player)) return;
    _lastSnapshot = player;
    final actor = player.actorPlayerId;
    final last = _actors[actor];
    if (last != null && player.turn < last.turn) return;
    if (last == null || last.turn != player.turn) {
      final consecutive = last != null && player.turn == last.turn + 1;
      _actors[actor] = _TurnOrders(
        player.turn,
        consecutive ? last.current : const {},
      );
    }
    _actors[actor]!.update(player);
  }

  /// A suspended query never consumes the review. Recheck the new snapshot
  /// when the current player regains control or playback finishes.
  Future<List<BypassAlert>?> review(
    PlayerMapView player, {
    required Object session,
    required bool Function() active,
    required Future<WorkerOptionsView?> Function(String) inspect,
    Set<String>? resume,
  }) async {
    if (!_playable(player)) return const [];
    observe(player, session: session);
    final tracked = _actors[player.actorPlayerId]!;
    if (tracked.turn != player.turn) return const [];
    final initial = !tracked.reviewed || resume != null;
    final ids = tracked.pending(resume);
    if (!initial && ids.isEmpty) return const [];
    bool current() =>
        active() &&
        identical(_session, session) &&
        identical(_lastSnapshot, player);
    final alerts = await _inspectOrders(player, ids, current, inspect);
    if (alerts == null || !current()) return null;
    if (initial) alerts.addAll(_interruptions(player, tracked, resume));
    tracked.reportedStops.addAll(tracked.stops);
    tracked.reviewed = true;
    return alerts;
  }

  Future<List<BypassAlert>?> _inspectOrders(
    PlayerMapView player,
    Iterable<String> ids,
    bool Function() current,
    Future<WorkerOptionsView?> Function(String) inspect,
  ) async {
    final alerts = <BypassAlert>[];
    for (final id in ids) {
      final worker = _visibleWorker(player, id);
      if (worker == null) continue;
      if (!current()) return null;
      final stop = player.visibleBypassStop(worker);
      final options = stop != null && worker.movementUnits == 0
          ? null
          : await inspect(id);
      if (!current()) return null;
      final alert = stop == null
          ? _assessment(worker, player, options)
          : _stopped(worker, player, stop, options);
      if (alert != null) alerts.add(alert);
    }
    return alerts;
  }

  BypassAlert _stopped(
    VisibleUnitView worker,
    PlayerMapView player,
    BypassStopView stop,
    WorkerOptionsView? options,
  ) {
    final valid =
        options != null &&
        options.isCurrentFor(player, worker.id) &&
        options.bypassReview == null;
    final plans = valid
        ? options.roadPlans.where((plan) => plan.bypass != null)
        : const <RoadPlanView>[];
    // Only the engine can offer a fresh path. Prefer the original endpoint
    // when it is still served, then the best remaining bypass in engine order.
    return BypassAlert(
      worker,
      interrupted: true,
      checkFailed: worker.movementUnits > 0 && !valid,
      alternative:
          plans.where((plan) => plan.bypass == stop.endpoint).firstOrNull ??
          plans.firstOrNull,
    );
  }

  BypassAlert? _assessment(
    VisibleUnitView worker,
    PlayerMapView player,
    WorkerOptionsView? options,
  ) {
    if (options == null ||
        !options.isCurrentFor(player, worker.id) ||
        options.bypassReview == null) {
      return BypassAlert(worker);
    }
    final result = options.bypassReview!;
    if (result.reason == BypassReviewReasonView.onTrack) return null;
    return BypassAlert(
      worker,
      review: result,
      alternative: options.roadPlans.where((p) => p.bypass != null).firstOrNull,
    );
  }

  Iterable<BypassAlert> _interruptions(
    PlayerMapView player,
    _TurnOrders orders,
    Set<String>? resume,
  ) sync* {
    for (final entry in orders.missing.entries) {
      if (resume != null && !resume.contains(entry.key)) continue;
      final worker = _visibleWorker(player, entry.key);
      if (worker == null ||
          worker.bypassStop != null ||
          worker.workerJob != null ||
          worker.workerAssignment != null ||
          worker.queuedTarget != null ||
          _completed(player, entry.value)) {
        continue;
      }
      yield BypassAlert(worker, interrupted: true);
    }
  }

  // Another worker may have finished the endpoint but left an earlier
  // gap. Mirror the engine's full path completion check.
  bool _completed(PlayerMapView player, List<MapHexCoordinate> path) =>
      path.every((hex) {
        if (player.cityAt(hex)?.ownerPlayerId == player.actorPlayerId) {
          return true;
        }
        final road = player.roadAt(hex);
        return road?.network != null &&
            road?.condition == TransportConditionView.operational;
      });

  VisibleUnitView? _visibleWorker(PlayerMapView player, String id) {
    final unit = player.controlledUnitById(id);
    return unit != null &&
            unit.kind == VisibleUnitKind.worker &&
            player.fog.visibilityAt(unit.coordinate) ==
                MapFogVisibilityView.visible
        ? unit
        : null;
  }

  bool _playable(PlayerMapView player) =>
      player.turnView.ownState == RecipientTurnStateView.active &&
      player.turnView.canEndTurn &&
      !player.turnView.ownSubmitted &&
      !player.turnView.outcome.isTerminal;
}
