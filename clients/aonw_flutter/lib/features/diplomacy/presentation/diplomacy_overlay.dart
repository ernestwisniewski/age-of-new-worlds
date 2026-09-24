import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_panel.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../application/diplomacy_state.dart';
import '../application/resource_trade_offers_state.dart';
import '../read_model/diplomacy_view.dart';
import 'diplomacy_copy.dart';
import 'diplomacy_history_section.dart';
import 'resource_trade_editor.dart';

part 'diplomacy_cards.dart';
part 'diplomacy_composer.dart';
part 'diplomacy_panel.dart';

final class DiplomacyOverlay extends StatelessWidget {
  const DiplomacyOverlay({
    required this.actorPlayerId,
    required this.view,
    required this.state,
    required this.open,
    required this.onOpenChanged,
    required this.onAction,
    this.playerNames = const {},
    this.inspectionScope,
    this.onInspectHistory,
    this.onInspectTradeOffers,
    this.initialTargetPlayerId,
    this.initialTrade = false,
    this.readOnly = false,
    super.key,
  });

  final ValueChanged<String>? onInspectTradeOffers;
  final Object? inspectionScope;
  final void Function(String counterpart, {bool earlier})? onInspectHistory;
  final bool readOnly;
  final String actorPlayerId;
  final DiplomacyView view;
  final DiplomacyState state;
  final bool open;
  final ValueChanged<bool>? onOpenChanged;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final bool initialTrade;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    return Stack(
      children: [
        _trigger(context, copy),
        if (open)
          Positioned(
            top: AonwHudSideMenuLayout.top(context),
            left: AonwHudSideMenuLayout.panelLeft(context),
            bottom: AonwSpacing.md,
            width: math.max(
              0,
              math.min(
                720,
                MediaQuery.sizeOf(context).width -
                    AonwHudSideMenuLayout.panelLeft(context) -
                    12,
              ),
            ),
            child: MapGamepadRegion(
              section: MapHudSection.globalActions,
              priority: MapGamepadPriority.panel,
              onCancel: () => onOpenChanged?.call(false),
              child: SafeArea(
                child: AonwPanel(
                  semanticLabel: copy.title,
                  maxWidth: 720,
                  padding: const EdgeInsets.all(AonwSpacing.md),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _header(context, copy),
                        Expanded(
                          child: DiplomacyPanel(
                            key: ValueKey(actorPlayerId),
                            inspectionScope: inspectionScope,
                            onInspectHistory: onInspectHistory,
                            onInspectTradeOffers: onInspectTradeOffers,
                            readOnly: readOnly,
                            actorPlayerId: actorPlayerId,
                            playerNames: playerNames,
                            view: view,
                            state: state,
                            onAction: onAction,
                            initialTargetPlayerId: initialTargetPlayerId,
                            initialTrade: initialTrade,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _header(BuildContext context, DiplomacyCopy copy) => Row(
    children: [
      Expanded(
        child: Text(copy.title, style: Theme.of(context).textTheme.titleLarge),
      ),
      IconButton(
        key: const ValueKey('close-diplomacy'),
        tooltip: copy.close,
        onPressed: () => onOpenChanged?.call(false),
        icon: const Icon(Icons.close),
      ),
    ],
  );

  Widget _trigger(BuildContext context, DiplomacyCopy copy) => Positioned(
    top: AonwHudSideMenuLayout.actionTop(context, AonwHudSideAction.diplomacy),
    left: AonwHudSideMenuLayout.actionLeft(
      context,
      AonwHudSideAction.diplomacy,
    ),
    child: AonwHudIconButton(
      key: const ValueKey('open-diplomacy'),
      tooltip: copy.open,
      onPressed: onOpenChanged == null ? null : () => onOpenChanged!(!open),
      active: open,
      icon: const Icon(Icons.handshake),
    ),
  );
}

Widget _heading(BuildContext context, String value) => Padding(
  padding: const EdgeInsets.only(top: AonwSpacing.md),
  child: Text(value, style: Theme.of(context).textTheme.titleMedium),
);
