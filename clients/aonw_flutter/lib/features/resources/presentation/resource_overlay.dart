import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import 'resource_breakdown.dart';
import 'resource_strip.dart';
import 'strategic_resource_panel.dart';
import 'strategic_resource_upkeep.dart';

final class ResourceOverlay extends StatelessWidget {
  const ResourceOverlay({
    required this.player,
    required this.open,
    required this.onOpen,
    required this.onClose,
    this.onCity,
    this.onTradePartner,
    this.fuelActions,
    this.turnTimeline,
    this.menu,
    super.key,
  });
  final PlayerMapView player;
  final ResourcePopup? open;
  final ValueChanged<ResourcePopup>? onOpen;
  final VoidCallback onClose;
  final ValueChanged<String>? onCity;
  final ValueChanged<String>? onTradePartner;
  final FuelActions? fuelActions;
  final Widget? turnTimeline;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final grouped = menu != null || AonwHudFrame.reservesMenu(context);
    final safe = MediaQuery.paddingOf(context);
    final inset = grouped ? AonwMapStyle.inset : 8.0;
    return Stack(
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
          top: safe.top + (grouped ? inset : 6),
          left: safe.left + inset,
          right: safe.right + inset,
          child: Align(
            alignment: grouped ? Alignment.topLeft : Alignment.topRight,
            child: ResourceStrip(
              player: player,
              open: open,
              onOpen: onOpen,
              menu: menu,
              onClose: onClose,
            ),
          ),
        ),
        if (open case final kind?)
          Positioned.fill(
            child: _ResourcePanel(
              key: ValueKey((player.actorPlayerId, kind)),
              player: player,
              kind: kind,
              onOpen: grouped ? onOpen : null,
              onClose: onClose,
              onCity: onCity,
              onTradePartner: onTradePartner,
              fuelActions: fuelActions,
              turnTimeline: turnTimeline,
            ),
          ),
      ],
    );
  }
}

/// The compact breakdown belongs to the HUD. Only its explicit economy
/// action replaces it with a modal, closed independently of the map selection.
final class _ResourcePanel extends StatefulWidget {
  const _ResourcePanel({
    required this.player,
    required this.kind,
    required this.onOpen,
    required this.onClose,
    required this.onCity,
    required this.onTradePartner,
    required this.fuelActions,
    required this.turnTimeline,
    super.key,
  });

  final PlayerMapView player;
  final ResourcePopup kind;
  final ValueChanged<ResourcePopup>? onOpen;
  final VoidCallback onClose;
  final ValueChanged<String>? onCity;
  final ValueChanged<String>? onTradePartner;
  final FuelActions? fuelActions;
  final Widget? turnTimeline;

  @override
  State<_ResourcePanel> createState() => _ResourcePanelState();
}

final class _ResourcePanelState extends State<_ResourcePanel> {
  bool _economy = false;

  @override
  Widget build(BuildContext context) => MapGamepadRegion(
    key: ValueKey(_economy),
    section: MapHudSection.topResources,
    priority: _economy ? MapGamepadPriority.modal : MapGamepadPriority.popup,
    onCancel: widget.onClose,
    // Focus the two turn shortcuts before paging through the timeline.
    scrollBeforeFocus:
        widget.kind != ResourcePopup.turn || widget.onOpen == null,
    child: _economy
        ? _inventory()
        : ResourceBreakdown(
            player: widget.player,
            kind: widget.kind,
            onOpen: widget.onOpen,
            turnTimeline: widget.turnTimeline,
            onClose: widget.onClose,
            onCity: widget.onCity,
            onOpenEconomy: widget.kind == ResourcePopup.resources
                ? () => setState(() => _economy = true)
                : null,
          ),
  );

  Widget _inventory() => Stack(
    fit: StackFit.expand,
    children: [
      ModalBarrier(color: Colors.black54, onDismiss: widget.onClose),
      SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: StrategicResourcePanel(
              player: widget.player,
              onClose: widget.onClose,
              onCity: widget.onCity,
              onTradePartner: widget.onTradePartner,
              fuelActions: widget.fuelActions,
              opaque: true,
            ),
          ),
        ),
      ),
    ],
  );
}
