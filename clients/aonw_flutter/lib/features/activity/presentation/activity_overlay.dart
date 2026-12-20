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
            constraints: const BoxConstraints(maxWidth: 520),
            child: MapGamepadRegion(
              section: MapHudSection.globalActions,
              priority: MapGamepadPriority.panel,
              onCancel: () => onOpenChanged?.call(false),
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
      ),
    ),
  );
}
