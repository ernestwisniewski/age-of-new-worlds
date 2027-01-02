import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/empire_overview_state.dart';
import 'empire_browser.dart';
import 'empire_overview_panel.dart';
import 'empire_stability_links.dart';

final class EmpireOverviewOverlay extends StatelessWidget {
  const EmpireOverviewOverlay({
    required this.open,
    required this.state,
    required this.player,
    required this.onOpenChanged,
    required this.onRetry,
    required this.onUnit,
    required this.onCity,
    this.onProduction,
    this.onRoad,
    this.onPlanRepairs,
    this.onResearch,
    this.onContact,
    this.memory,
    this.onReturn,
    this.stabilityActions,
    super.key,
  });
  final bool open;
  final EmpireOverviewState? state;
  final PlayerMapView player;
  final ValueChanged<bool>? onOpenChanged;
  final VoidCallback onRetry;
  final ValueChanged<String> onUnit;
  final ValueChanged<String> onCity;
  final ValueChanged<String>? onProduction;
  final ValueChanged<MapHexCoordinate>? onRoad;
  final VoidCallback? onPlanRepairs;
  final VoidCallback? onResearch;
  final ValueChanged<String>? onContact;
  final EmpireBrowserMemory? memory;
  final VoidCallback? onReturn;
  final EmpireStabilityActions? stabilityActions;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: AonwHudSideMenuLayout.actionTop(context, AonwHudSideAction.empire),
        left: AonwHudSideMenuLayout.actionLeft(
          context,
          AonwHudSideAction.empire,
        ),
        child: AonwHudIconButton(
          key: const ValueKey('open-empire'),
          tooltip: onReturn == null
              ? context.aonwL10n.commonEmpire
              : context.aonwL10n.empireReturn,
          active: open,
          onPressed: onOpenChanged == null
              ? null
              : onReturn ?? () => onOpenChanged!(!open),
          icon: Icon(
            onReturn == null ? Icons.account_balance : Icons.arrow_back,
          ),
          mapIcon: onReturn == null
              ? AonwToolbarIconData.cityFilled
              : AonwToolbarIconData.back,
        ),
      ),
      if (open) _panel(context),
    ],
  );

  Widget _panel(BuildContext context) => Positioned.fill(
    child: SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: MediaQuery.sizeOf(context).height * .09,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: MapGamepadRegion(
              section: MapHudSection.globalActions,
              priority: MapGamepadPriority.panel,
              onCancel: () => onOpenChanged?.call(false),
              child: EmpireOverviewPanel(
                memory: memory,
                state: state,
                player: player,
                onClose: () => onOpenChanged?.call(false),
                onRetry: onRetry,
                onUnit: onUnit,
                onCity: onCity,
                onProduction: onProduction,
                onRoad: onRoad,
                onPlanRepairs: onPlanRepairs,
                onResearch: onResearch,
                onContact: onContact,
                stabilityActions: stabilityActions,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
