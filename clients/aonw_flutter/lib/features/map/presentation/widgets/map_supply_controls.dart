import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../l10n/l10n.dart';
import '../../../unit_actions/read_model/unit_action_options_view.dart';
import '../../application/map_interaction_state.dart';
import '../../read_model/player_map_view.dart';
import '../map_palette.dart';
import '../map_supply.dart';
import 'map_supply_disruptions.dart';

/// The toolbar and the unit sheet operate on the same local map preference.
final class MapSupplyControls extends InheritedWidget {
  const MapSupplyControls({
    required this.showing,
    required this.onToggle,
    this.recovery,
    this.onRecover,
    this.bypass,
    this.onLocate,
    required super.child,
    super.key,
  });

  final bool showing;
  final VoidCallback? onToggle;
  final ArmySupplyRecoveryView? recovery;
  final VoidCallback? onRecover;
  final SupplyBypassCallbacks? bypass;
  final SupplyLocationCallback? onLocate;

  static MapSupplyControls? maybeOf(BuildContext context) {
    final controls = context
        .dependOnInheritedWidgetOfExactType<MapSupplyControls>();
    return controls?.onToggle == null ? null : controls;
  }

  String tooltip(BuildContext context) =>
      showing ? context.aonwL10n.supplyMapHide : context.aonwL10n.supplyMapShow;

  @override
  bool updateShouldNotify(MapSupplyControls oldWidget) =>
      showing != oldWidget.showing ||
      onToggle != oldWidget.onToggle ||
      recovery != oldWidget.recovery ||
      onRecover != oldWidget.onRecover ||
      bypass != oldWidget.bypass ||
      onLocate != oldWidget.onLocate;
}

/// Only a preview or an explicitly enabled layer takes space over the map.
final class MapSupplyLegend extends StatelessWidget {
  const MapSupplyLegend({
    required this.player,
    required this.interaction,
    super.key,
  });

  final PlayerMapView player;
  final MapInteractionState interaction;

  @override
  Widget build(BuildContext context) {
    final controls = MapSupplyControls.maybeOf(context);
    final map = selectedSupplyMap(interaction, player);
    final target = interaction.currentRouteFor(player)?.destination;
    if (controls == null ||
        map == null ||
        (!controls.showing && target == null)) {
      return const SizedBox.shrink();
    }
    final status = interaction.actionDeck!.options!.supply!.status;
    final destination = target == null ? null : supplyAt(map, player, target);
    final placement = _placement(context);
    final locate = controls.onLocate;
    final report = destination == null && locate != null && map.hasDisruptions;
    return Positioned(
      left: placement.left,
      right: placement.right,
      top: placement.top,
      child: Center(
        child: report
            ? MapSupplyDisruptions(
                key: ValueKey((player, map, interaction.selectedUnitId)),
                player: player,
                map: map,
                status: status,
                symbols: _symbols(context, map),
                onLocate: locate,
                onRecover: controls.onRecover,
                bypass: controls.bypass,
              )
            : _legend(context, controls, map, status, destination),
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    MapSupplyControls controls,
    ArmySupplyMapView map,
    ArmySupplyStatusView status,
    SupplyCoverage? destination,
  ) => IgnorePointer(
    child: AonwHudSurface(
      key: const ValueKey('map-supply-legend'),
      maxWidth: 480,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      liveRegion: destination != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (destination != null)
            _preview(context, controls, status, destination)
          else ...[
            Text(
              context.aonwL10n.unitSupplyStatus(status.name),
              textAlign: TextAlign.center,
              style: AonwTextStyles.bodyStrong.copyWith(fontSize: 13),
            ),
            _symbols(context, map),
          ],
        ],
      ),
    ),
  );

  // Keep the map center clear in landscape by sharing the row with the
  // side actions whenever it has room. Reserve the opposite player badge.
  ({double left, double right, double top}) _placement(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final left = AonwHudSideMenuLayout.panelLeft(context);
    final right = padding.right + left - padding.left;
    final lastAction = AonwHudFrame.reservesMenu(context)
        ? AonwHudSideAction.diplomacy
        : AonwHudSideAction.save;
    final afterActions =
        AonwHudSideMenuLayout.actionLeft(context, lastAction) +
        AonwHudSideMenuLayout.extent +
        AonwSpacing.sm;
    final fits = MediaQuery.sizeOf(context).width - afterActions - right >= 220;
    if (afterActions > left && fits) {
      return (
        left: afterActions,
        right: right,
        top: AonwHudSideMenuLayout.top(context),
      );
    }
    return (
      left: left,
      right: right,
      top: AonwHudSideMenuLayout.panelTop(context),
    );
  }

  Widget _symbols(BuildContext context, ArmySupplyMapView map) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 4,
    children: [
      if (map.city.isNotEmpty)
        _key(context, Icons.fort_outlined, 'city', MapPalette.unitSuccess),
      if (map.road.isNotEmpty)
        _key(context, Icons.texture, 'road', MapPalette.routeSecondary),
      if (map.blockades.isNotEmpty)
        _key(context, Icons.close, 'blockade', MapPalette.roadBlockade),
      if (map.threatened.isNotEmpty)
        _key(context, Icons.priority_high, 'threat', MapPalette.unitWarning),
    ],
  );

  Widget _key(BuildContext context, IconData icon, String name, Color color) =>
      Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(icon, size: 15, color: color),
            ),
            TextSpan(text: ' ${context.aonwL10n.supplyMapKey(name)}'),
          ],
        ),
        style: AonwTextStyles.labelSmall,
      );

  Widget _preview(
    BuildContext context,
    MapSupplyControls controls,
    ArmySupplyStatusView current,
    SupplyCoverage coverage,
  ) {
    final summary = _destination(context, current, coverage);
    final plan = controls.recovery;
    final route = interaction.currentRouteFor(player);
    if (plan == null || route == null || !plan.matchesRoute(route)) {
      return summary;
    }
    final supply = interaction.actionDeck!.options!.supply!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (interaction.returningToSupply && plan.estimatedTurns > 1)
          Text(
            context.aonwL10n.supplyReturnGuard,
            key: const ValueKey('supply-return-guard'),
            textAlign: TextAlign.center,
            style: AonwTextStyles.bodyStrong.copyWith(
              fontSize: 13,
              color: MapPalette.unitSuccess,
            ),
          )
        else
          summary,
        Text(
          context.aonwL10n.supplyRecoveryHealing(
            supply.recoveryPerTurn,
            plan.recoveryPerTurn,
          ),
          key: const ValueKey('supply-recovery-healing'),
          textAlign: TextAlign.center,
          style: AonwTextStyles.body.copyWith(fontSize: 12),
        ),
      ],
    );
  }

  Widget _destination(
    BuildContext context,
    ArmySupplyStatusView current,
    SupplyCoverage coverage,
  ) {
    final l10n = context.aonwL10n;
    final supplied =
        current == ArmySupplyStatusView.city ||
        current == ArmySupplyStatusView.road;
    final (kind, color) = switch (coverage) {
      SupplyCoverage.none => (
        supplied ? 'lost' : 'none',
        MapPalette.unitWarning,
      ),
      SupplyCoverage.unknown => ('unknown', MapPalette.unitTextBright),
      SupplyCoverage.road || SupplyCoverage.city => (
        supplied ? coverage.name : 'restored',
        MapPalette.unitSuccess,
      ),
    };
    final label = l10n.supplyMapKey('destination');
    final result = l10n.supplyMapDestination(kind);
    return Text(
      '$label · $result',
      key: const ValueKey('map-supply-destination'),
      textAlign: TextAlign.center,
      style: AonwTextStyles.bodyStrong.copyWith(
        fontSize: 13,
        color: MediaQuery.highContrastOf(context)
            ? Theme.of(context).colorScheme.onSurface
            : color,
      ),
    );
  }
}
