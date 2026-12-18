import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import 'resource_breakdown.dart';
import 'resource_strip.dart';
import 'strategic_resource_panel.dart';

final class ResourceOverlay extends StatelessWidget {
  const ResourceOverlay({
    required this.player,
    required this.open,
    required this.onOpen,
    required this.onClose,
    this.onCity,
    this.onTradePartner,
    super.key,
  });
  final PlayerMapView player;
  final ResourcePopup? open;
  final ValueChanged<ResourcePopup>? onOpen;
  final VoidCallback onClose;
  final ValueChanged<String>? onCity;
  final ValueChanged<String>? onTradePartner;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (open != null)
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('resource-dismiss'),
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            excludeFromSemantics: true,
          ),
        ),
      Positioned(
        key: const ValueKey('resource-strip-position'),
        top:
            MediaQuery.paddingOf(context).top +
            (AonwHudFrame.reservesMenu(context) ? 5 : 6),
        left:
            MediaQuery.paddingOf(context).left +
            (AonwHudFrame.reservesMenu(context) ? 84 : 8),
        right:
            MediaQuery.paddingOf(context).right +
            (AonwHudFrame.reservesMenu(context) ? 11 : 8),
        child: Align(
          alignment: Alignment.topRight,
          child: ResourceStrip(player: player, open: open, onOpen: onOpen),
        ),
      ),
      if (open case final kind?) _popup(context, kind),
    ],
  );

  Widget _popup(BuildContext context, ResourcePopup kind) {
    final panel = MapGamepadRegion(
      section: MapHudSection.topResources,
      priority: MapGamepadPriority.popup,
      onCancel: onClose,
      scrollBeforeFocus: true,
      child: switch (kind) {
        ResourcePopup.resources => StrategicResourcePanel(
          player: player,
          onClose: onClose,
          onCity: onCity,
          onTradePartner: onTradePartner,
        ),
        _ => ResourceBreakdown(
          key: ValueKey(kind),
          player: player,
          kind: kind,
          onClose: onClose,
          onCity: onCity,
        ),
      },
    );
    if (kind == ResourcePopup.resources) {
      return Positioned(
        top: MediaQuery.paddingOf(context).top + 62,
        right: 12,
        bottom: MediaQuery.paddingOf(context).bottom + 12,
        width: math.min(920, MediaQuery.sizeOf(context).width - 24),
        child: Align(alignment: Alignment.topRight, child: panel),
      );
    }
    return Positioned.fill(child: panel);
  }
}
