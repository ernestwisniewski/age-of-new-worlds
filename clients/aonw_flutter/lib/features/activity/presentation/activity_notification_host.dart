import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../workers/presentation/improvement_damage_locations.dart';
import '../application/activity_notification_inbox.dart';
import '../application/road_damage_inbox.dart';
import '../read_model/activity_history_view.dart';
import 'activity_notification_card.dart';
import 'road_damage_notification.dart';

part 'activity_notification_lifecycle.dart';

final class ActivityNotificationHost extends StatefulWidget {
  const ActivityNotificationHost({
    required this.session,
    required this.player,
    required this.readLatest,
    required this.onHistory,
    required this.onFocus,
    this.roadDamageInbox,
    this.onPlanRepairs,
    this.blocked = false,
    this.deferDisplay = false,
    this.enabled = true,
    this.duration = const Duration(seconds: 8),
    super.key,
  }) : assert(duration > Duration.zero);

  final Object session;
  final PlayerMapView player;
  final Future<ActivityHistoryView?> Function() readLatest;
  final VoidCallback onHistory;
  final ValueChanged<MapHexCoordinate> onFocus;
  final RoadDamageInbox? roadDamageInbox;
  final VoidCallback? onPlanRepairs;
  final bool blocked;

  /// Keep collecting events while the map announces a turn. Only their
  /// display and expiry wait for the banner to clear.
  final bool deferDisplay;
  final bool enabled;
  final Duration duration;

  @override
  State<ActivityNotificationHost> createState() =>
      _ActivityNotificationHostState();
}

final class _ActivityNotificationHostState
    extends State<ActivityNotificationHost>
    with WidgetsBindingObserver {
  final _inbox = ActivityNotificationInbox();
  late final _localDamage = RoadDamageInbox();
  RoadDamageInbox get _damage => widget.roadDamageInbox ?? _localDamage;
  Timer? _timer;
  ActivityNotification? _timed;
  var _held = false;
  Object? _attemptedStamp;
  var _request = 0;
  var _inFlight = false;
  var _foreground = true;
  var _tickerActive = true;

  Object get _scope => (
    widget.session,
    widget.player.actorPlayerId,
    widget.player.stamp.mapHash,
    widget.player.stamp.rulesetHash,
    widget.enabled,
  );
  bool get _paused =>
      widget.blocked || !widget.enabled || !_foreground || !_tickerActive;

  @override
  void initState() {
    super.initState();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    _synchronize();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerActive = TickerMode.valuesOf(context).enabled;
    _synchronize();
  }

  @override
  void didUpdateWidget(ActivityNotificationHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) _cancelTimer();
    _synchronize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _foreground = state == AppLifecycleState.resumed);
    _synchronize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelTimer();
    super.dispose();
  }

  void _change(VoidCallback update) => setState(update);

  @override
  Widget build(BuildContext context) {
    final items = _inbox.items;
    final damage = _damage.pending;
    final sites = _damage.improvements;
    if (_paused || widget.deferDisplay || (items.isEmpty && _damage.isEmpty)) {
      return const SizedBox.shrink();
    }
    return MapGamepadRegion(
      section: MapHudSection.globalActions,
      child: SingleChildScrollView(
        key: const ValueKey('activity-notifications'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (damage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
                child: RoadDamageNotification(
                  key: ValueKey(_scope),
                  roads: damage,
                  stops: widget.player.repairStops,
                  onPlan: widget.onPlanRepairs,
                  onFocus: (hex) => _resolveDamage(damage, hex),
                  onDismiss: () => _resolveDamage(damage, null),
                ),
              ),
            if (sites.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
                child: ImprovementDamageLocations(
                  key: ValueKey((_scope, 'sites')),
                  player: widget.player,
                  sites: sites,
                  onPlan: damage.isEmpty ? widget.onPlanRepairs : null,
                  onUnit: (id) => _visitCrew(sites, id),
                  onFocus: (hex) => _resolveDamage(sites, hex),
                  onDismiss: () => _resolveDamage(sites, null),
                ),
              ),
            for (final item in items)
              Padding(
                key: ValueKey((
                  'activity-notification-slot',
                  item.entry.sequence,
                )),
                padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
                child: _card(item),
              ),
          ],
        ),
      ),
    );
  }

  void _visitCrew(List<MapHexCoordinate> sites, String id) {
    if (!mounted ||
        _paused ||
        widget.deferDisplay ||
        !identical(sites, _damage.improvements)) {
      return;
    }
    final player = widget.player;
    final unit = player.controlledUnitById(id);
    if (unit == null) return;
    final stop = player.visibleImprovementRepairStop(unit);
    if (stop == null || !sites.contains(stop.endpoint)) return;
    _change(() => _damage.dismiss(sites, stop.endpoint));
    _syncTimer();
    widget.onFocus(unit.coordinate);
  }

  void _resolveDamage(List<MapHexCoordinate> damage, MapHexCoordinate? hex) {
    if (!mounted ||
        _paused ||
        widget.deferDisplay ||
        (!identical(damage, _damage.pending) &&
            !identical(damage, _damage.improvements))) {
      return;
    }
    _change(() => _damage.dismiss(damage, hex));
    _syncTimer();
    if (hex != null) widget.onFocus(hex);
  }

  Widget _card(ActivityNotification item) {
    final entry = item.entry;
    final coordinate =
        entry.coordinate ?? entry.subjects.firstOrNull?.coordinate;
    final revealed =
        !item.grouped &&
        coordinate != null &&
        widget.player.fog.visibilityAt(coordinate) !=
            MapFogVisibilityView.hidden;
    return ActivityNotificationCard(
      key: ValueKey(('activity-notification', entry.sequence)),
      notification: item,
      playerNames: {for (final p in widget.player.participants) p.id: p.name},
      onInteraction: (held) => _interact(entry.sequence, held),
      onDismiss: () => _dismiss(entry.sequence),
      onHistory: _openHistory,
      onFocus: revealed
          ? () {
              _dismiss(entry.sequence);
              widget.onFocus(coordinate);
            }
          : null,
    );
  }
}
