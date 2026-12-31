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
  });

  final VisibleUnitView worker;
  final BypassReviewView? review;
  final RoadPlanView? alternative;
  final bool interrupted;

  String get reason =>
      interrupted ? 'interrupted' : review?.reason.name ?? 'unverified';
}

typedef _Orders = Map<String, List<MapHexCoordinate>>;

final class _TurnOrders {
  _TurnOrders(this.turn, _Orders orders, _Orders previous)
    : missing = Map.of(previous) {
    update(orders);
  }

  final int turn;
  late _Orders current;
  final _Orders missing;
  bool reviewed = false;

  void update(_Orders orders) {
    current = orders;
    // Once seen active this turn, a job can be canceled by the owner
    // while the first review is still waiting for a response.
    missing.removeWhere((id, _) => orders.containsKey(id));
  }
}

/// Keep the unfinished paths between turns. A completed link and a
/// stopped worker both lose their job in the incoming snapshot.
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
    final orders = _ownedOrders(player);
    if (last == null || last.turn != player.turn) {
      final consecutive = last != null && player.turn == last.turn + 1;
      _actors[actor] = _TurnOrders(
        player.turn,
        orders,
        consecutive ? last.current : const {},
      );
    } else {
      last.update(orders);
    }
  }

  _Orders _ownedOrders(PlayerMapView player) => {
    for (final unit in player.units)
      if (unit.ownerPlayerId == player.actorPlayerId)
        if (unit.workerJob case RoadConstructionJobView(
          bypass: != null,
          :final path,
        ))
          unit.id: path,
  };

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
    if (tracked.turn != player.turn || tracked.reviewed && resume == null) {
      return const [];
    }
    bool current() =>
        active() &&
        identical(_session, session) &&
        identical(_lastSnapshot, player);
    final ids = tracked.current.keys;
    final alerts = await _inspectOrders(
      player,
      resume == null ? ids : ids.where(resume.contains),
      current,
      inspect,
    );
    if (alerts == null || !current()) return null;
    alerts.addAll(_interruptions(player, tracked, resume));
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
      final options = await inspect(id);
      if (!current()) return null;
      final alert = _assessment(worker, player, options);
      if (alert != null) alerts.add(alert);
    }
    return alerts;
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
