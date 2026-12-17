import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/map_view.dart';
import '../application/activity_state.dart';
import '../read_model/activity_history_view.dart';
import 'activity_panel.dart';

final class ActivityOverlay extends StatelessWidget {
  const ActivityOverlay({
    required this.open,
    required this.state,
    required this.playerNames,
    required this.onOpenChanged,
    required this.onCategory,
    required this.onEarlier,
    required this.onRetry,
    required this.onFocus,
    super.key,
  });
  final bool open;
  final ActivityState? state;
  final Map<String, String> playerNames;
  final ValueChanged<bool>? onOpenChanged;
  final ValueChanged<ActivityCategoryView?> onCategory;
  final VoidCallback onEarlier;
  final VoidCallback onRetry;
  final ValueChanged<MapHexCoordinate> onFocus;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        top: AonwHudSideMenuLayout.actionTop(
          context,
          AonwHudSideAction.activity,
        ),
        left: AonwHudSideMenuLayout.actionLeft(
          context,
          AonwHudSideAction.activity,
        ),
        child: AonwHudIconButton(
          key: const ValueKey('open-activity'),
          tooltip: context.aonwL10n.activityText('title'),
          active: open,
          onPressed: onOpenChanged == null ? null : () => onOpenChanged!(!open),
          icon: const Icon(Icons.history),
          mapIcon: AonwToolbarIconData.activityLog,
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
              child: ActivityPanel(
                state: state,
                playerNames: playerNames,
                onClose: () => onOpenChanged?.call(false),
                onCategory: onCategory,
                onEarlier: onEarlier,
                onRetry: onRetry,
                onFocus: onFocus,
              ),
            ),
          ),
        ),
    ],
  );
}
