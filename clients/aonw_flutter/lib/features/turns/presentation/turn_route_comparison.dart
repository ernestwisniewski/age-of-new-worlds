import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/location_direction.dart';
import '../../map/presentation/map_palette.dart';
import '../../map/read_model/map_scene.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import 'turn_route_alternative.dart';
import 'turn_route_inset.dart';
import 'turn_route_monitor.dart';

part 'turn_route_choices.dart';
part 'turn_route_priorities.dart';

final class TurnRouteComparison extends StatelessWidget {
  const TurnRouteComparison({
    required this.scene,
    required this.compact,
    required this.risk,
    required this.warnings,
    required this.alternative,
    required this.unitsPerPoint,
    super.key,
  });

  final MapScene scene;
  final bool compact;
  final TurnRouteRisk risk;
  VisibleUnitView get unit => risk.unit;
  final List<String> warnings;
  final TurnRouteAlternative alternative;
  final int unitsPerPoint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final inset = _inset();
    final summaries = _summaries(l10n);
    final paired =
        compact &&
        MediaQuery.sizeOf(context).width >= 490 &&
        MediaQuery.textScalerOf(context).scale(14) <= 15;
    return Semantics(
      liveRegion: true,
      child: Column(
        spacing: AonwSpacing.sm,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _advice(l10n),
          if (!compact) inset,
          if (paired) _sideBySide(summaries) else ...summaries,
          if (compact) ...[
            inset,
            Text(l10n.saferRouteInfo, style: AonwTextStyles.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget _sideBySide(List<Widget> summaries) => Row(
    spacing: AonwSpacing.sm,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [for (final summary in summaries) Expanded(child: summary)],
  );

  Widget _advice(AonwLocalizations l10n) {
    final advice = !alternative.changedTarget
        ? l10n.saferRouteSame
        : unit.merchantRoute != null
        ? l10n.saferRouteTrade
        : l10n.saferRouteChanged;
    return Text(
      advice,
      style: AonwTextStyles.bodyStrong.copyWith(
        color: AonwColorTokens.brandLight,
      ),
    );
  }

  Widget _inset() =>
      TurnRouteInset(scene: scene, risk: risk, alternative: alternative);

  Widget _current(AonwLocalizations l10n) => _summary(
    l10n,
    proposed: false,
    target: (unit.queuedRoute ?? unit.merchantRoute)!.target,
    turns: alternative.currentTurns,
    cost: alternative.currentCostUnits,
    notes: warnings,
  );

  List<Widget> _summaries(AonwLocalizations l10n) => [
    _current(l10n),
    _summary(
      l10n,
      proposed: true,
      target: alternative.target,
      turns: alternative.proposedTurns,
      cost: alternative.proposedCostUnits,
      notes: [l10n.saferRouteLower],
    ),
  ];

  String _destination(AonwLocalizations l10n, MapHexCoordinate hex) {
    final direction = locationDirection(l10n, unit.coordinate, hex);
    if (scene.player.fog.visibilityAt(hex) != MapFogVisibilityView.visible) {
      return direction;
    }
    final terrain = scene.knownTileAt(hex)?.displayTerrain;
    final location =
        scene.player.cityAt(hex)?.name ??
        (terrain == null ? null : l10n.hexInspectionTerrain(terrain.name));
    return location == null ? direction : '$location · $direction';
  }

  Widget _summary(
    AonwLocalizations l10n, {
    required bool proposed,
    required MapHexCoordinate target,
    required int turns,
    required int cost,
    required List<String> notes,
  }) {
    final accent = proposed
        ? MapPalette.withdrawalTarget
        : AonwColorTokens.warning;
    final title = proposed ? l10n.saferRouteProposed : l10n.saferRouteCurrent;
    return DecoratedBox(
      key: ValueKey(proposed ? 'turn-route-proposed' : 'turn-route-current'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        border: Border.all(color: accent.withAlpha(100)),
        color: AonwColorTokens.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Column(
          spacing: AonwSpacing.xs,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AonwSpacing.sm,
              children: [
                Text(
                  title,
                  style: AonwTextStyles.bodyStrong.copyWith(color: accent),
                ),
                Text(
                  _destination(l10n, target),
                  style: AonwTextStyles.bodySmall,
                ),
              ],
            ),
            _metrics(l10n, turns, cost),
            for (final note in notes)
              Text(
                note,
                style: AonwTextStyles.bodySmall.copyWith(color: accent),
              ),
          ],
        ),
      ),
    );
  }

  Widget _metrics(AonwLocalizations l10n, int turns, int cost) {
    final points = NumberFormat(
      '0.#',
      l10n.localeName,
    ).format(cost / unitsPerPoint);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AonwSpacing.md,
      children: [
        _metric(Icons.hourglass_top_rounded, l10n.moveTurnCost(turns)),
        _metric(
          Icons.directions_walk_rounded,
          l10n.merchantDestinationCost(points),
        ),
      ],
    );
  }

  Widget _metric(IconData icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AonwSpacing.xs,
    children: [
      Icon(icon, size: 16, color: AonwColorTokens.textSecondary),
      Flexible(child: Text(label, style: AonwTextStyles.bodyStrong)),
    ],
  );
}
