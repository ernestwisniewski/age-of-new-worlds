import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/empire_overview_state.dart';
import 'empire_overview_panel.dart';

final class EmpireOverviewOverlay extends StatelessWidget {
  const EmpireOverviewOverlay({
    required this.open,
    required this.state,
    required this.player,
    required this.onOpenChanged,
    required this.onRetry,
    required this.onUnit,
    required this.onCity,
    super.key,
  });
  final bool open;
  final EmpireOverviewState? state;
  final PlayerMapView player;
  final ValueChanged<bool>? onOpenChanged;
  final VoidCallback onRetry;
  final ValueChanged<String> onUnit;
  final ValueChanged<String> onCity;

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
          tooltip: context.aonwL10n.commonEmpire,
          active: open,
          onPressed: onOpenChanged == null ? null : () => onOpenChanged!(!open),
          icon: const Icon(Icons.account_balance),
          mapIcon: AonwToolbarIconData.cityFilled,
        ),
      ),
      if (open)
        Positioned(
          top:
              MediaQuery.paddingOf(context).top +
              MediaQuery.sizeOf(context).height * .09,
          bottom:
              MediaQuery.paddingOf(context).bottom +
              MediaQuery.sizeOf(context).height * .09,
          left: math.max(12, (MediaQuery.sizeOf(context).width - 860) / 2),
          width: math.min(860, MediaQuery.sizeOf(context).width - 24),
          child: MapGamepadRegion(
            section: MapHudSection.globalActions,
            priority: MapGamepadPriority.panel,
            onCancel: () => onOpenChanged?.call(false),
            child: SafeArea(
              child: EmpireOverviewPanel(
                state: state,
                player: player,
                onClose: () => onOpenChanged?.call(false),
                onRetry: onRetry,
                onUnit: onUnit,
                onCity: onCity,
              ),
            ),
          ),
        ),
    ],
  );
}
