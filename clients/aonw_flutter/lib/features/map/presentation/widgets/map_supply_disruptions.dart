import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_dialog_header.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../../l10n/l10n.dart';
import '../../../unit_actions/read_model/unit_action_options_view.dart';
import '../../../workers/read_model/worker_view.dart';
import '../../application/map_coordinator.dart'
    show SupplyBypassChoice, SupplyBypassResult;
import '../../read_model/map_view.dart';
import '../../read_model/player_map_view.dart';
import '../map_palette.dart';
import '../map_supply.dart';

part 'map_supply_bypass.dart';
part 'map_supply_report.dart';

typedef SupplyLocationCallback =
    void Function(MapHexCoordinate hex, String? unitId);

/// Kept only for the current player, selection and supply report. Navigation
/// always uses the same revision as the symbols the player tapped.
final class MapSupplyDisruptions extends StatefulWidget {
  const MapSupplyDisruptions({
    required this.player,
    required this.map,
    required this.status,
    required this.symbols,
    required this.onLocate,
    required this.onRecover,
    this.bypass,
    super.key,
  });

  final PlayerMapView player;
  final ArmySupplyMapView map;
  final ArmySupplyStatusView status;
  final Widget symbols;
  final SupplyLocationCallback onLocate;
  final VoidCallback? onRecover;
  final SupplyBypassCallbacks? bypass;

  String title(AonwLocalizations l10n) =>
      map.blockades.isEmpty &&
          map.disconnectedRoads.isEmpty &&
          map.cutUnitIds.isEmpty
      ? l10n.supplyThreatenedRoads
      : l10n.supplyDisruptions;

  @override
  State<MapSupplyDisruptions> createState() => _MapSupplyDisruptionsState();
}

final class _MapSupplyDisruptionsState extends State<MapSupplyDisruptions> {
  DialogRoute<void>? _route;

  @override
  void dispose() {
    // A resync or seat handoff must also retire an open private report.
    final route = _route;
    if (route != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    super.dispose();
  }

  Future<void> _open() async {
    if (_route != null) return;
    final route = DialogRoute<void>(
      context: context,
      builder: (context) => mounted
          ? _SupplyReport(
              data: widget,
              close: (action) {
                if (!mounted || _route?.isCurrent != true) return;
                Navigator.of(context).pop();
                action?.call();
              },
            )
          : const SizedBox.shrink(),
    );
    _route = route;
    await Navigator.of(context).push(route);
    _route = null;
  }

  @override
  Widget build(BuildContext context) {
    final map = widget.map;
    final l10n = context.aonwL10n;
    final status = l10n.unitSupplyStatus(widget.status.name);
    final cutCount = visibleCutUnits(map, widget.player).length;
    final counts = [
      if (cutCount > 0)
        (Icons.remove_circle_outline, cutCount, l10n.supplyCutUnits),
      if (map.blockades.isNotEmpty)
        (Icons.close, map.blockades.length, l10n.supplyMapKey('blockade')),
      if (map.threatened.isNotEmpty)
        (
          Icons.priority_high,
          map.threatened.length,
          l10n.supplyMapKey('threat'),
        ),
    ];
    final label = [
      widget.title(l10n),
      status,
      for (final (_, count, title) in counts) '$title · $count',
    ].join('\n');
    return AonwHudSurface(
      key: const ValueKey('map-supply-legend'),
      maxWidth: 420,
      padding: EdgeInsets.zero,
      child: Semantics(
        label: label,
        button: true,
        excludeSemantics: true,
        onTap: _open,
        child: Tooltip(
          message: label,
          child: InkWell(
            key: const ValueKey('open-supply-disruptions'),
            borderRadius: BorderRadius.circular(AonwRadii.panel),
            onTap: () => unawaited(_open()),
            child: _summary(l10n, counts),
          ),
        ),
      ),
    );
  }

  Widget _summary(
    AonwLocalizations l10n,
    List<(IconData, int, String)> counts,
  ) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AonwSizes.minimumInteractive),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title(l10n),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AonwTextStyles.bodyStrong.copyWith(
                    fontSize: 12,
                    height: 1.15,
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  children: [
                    for (final (icon, count, _) in counts) _count(icon, count),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
    ),
  );

  Widget _count(IconData icon, int count) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 3,
    children: [
      Icon(
        icon,
        size: 16,
        color: icon == Icons.priority_high
            ? MapPalette.unitWarning
            : MapPalette.roadBlockade,
      ),
      Text('$count', style: AonwTextStyles.bodyStrong.copyWith(fontSize: 12)),
    ],
  );
}
