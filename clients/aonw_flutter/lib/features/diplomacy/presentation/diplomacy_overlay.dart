import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_button_styles.dart';
import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_gold_divider.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../application/diplomacy_state.dart';
import '../application/resource_trade_offers_state.dart';
import '../read_model/diplomacy_view.dart';
import 'diplomacy_copy.dart';
import 'diplomacy_history_section.dart';
import 'diplomacy_section_heading.dart';
import 'resource_trade_editor.dart';

part 'diplomacy_cards.dart';
part 'diplomacy_composer.dart';
part 'diplomacy_header.dart';
part 'diplomacy_panel.dart';

final class DiplomacyOverlay extends StatelessWidget {
  const DiplomacyOverlay({
    required this.actorPlayerId,
    required this.view,
    required this.state,
    required this.open,
    required this.onOpenChanged,
    required this.onAction,
    this.currentTurn,
    this.showTrigger = true,
    this.playerNames = const {},
    this.inspectionScope,
    this.onInspectHistory,
    this.onInspectTradeOffers,
    this.returnButton,
    this.initialTargetPlayerId,
    this.initialTrade = false,
    this.initialTruce = false,
    this.readOnly = false,
    super.key,
  }) : assert(!initialTrade || !initialTruce);

  final ValueChanged<String>? onInspectTradeOffers;
  final Widget? returnButton;
  final Object? inspectionScope;
  final void Function(String counterpart, {bool earlier})? onInspectHistory;
  final bool readOnly;
  final bool showTrigger;
  final String actorPlayerId;
  final int? currentTurn;
  final DiplomacyView view;
  final DiplomacyState state;
  final bool open;
  final ValueChanged<bool>? onOpenChanged;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final bool initialTrade;
  final bool initialTruce;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    return Stack(
      children: [
        if (showTrigger) _trigger(context, copy),
        if (open)
          Positioned(
            top: AonwHudSideMenuLayout.top(context),
            left: AonwHudSideMenuLayout.panelLeft(context),
            bottom: AonwSpacing.md,
            right: AonwSpacing.lg,
            child: MapGamepadRegion(
              section: MapHudSection.globalActions,
              priority: MapGamepadPriority.panel,
              onCancel: () => onOpenChanged?.call(false),
              child: SafeArea(
                left: false,
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: view.relations.isEmpty ? 400 : 896,
                      maxHeight: MediaQuery.sizeOf(context).height * 0.86,
                    ),
                    child: _panel(copy),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _panel(DiplomacyCopy copy) => Semantics(
    container: true,
    label: copy.title,
    child: AonwModalSurface(
      child: DiplomacyPanel(
        key: ValueKey(actorPlayerId),
        returnButton: returnButton,
        onClose: () => onOpenChanged?.call(false),
        inspectionScope: inspectionScope,
        onInspectHistory: onInspectHistory,
        onInspectTradeOffers: onInspectTradeOffers,
        readOnly: readOnly,
        actorPlayerId: actorPlayerId,
        currentTurn: currentTurn,
        playerNames: playerNames,
        view: view,
        state: state,
        onAction: onAction,
        initialTargetPlayerId: initialTargetPlayerId,
        initialTrade: initialTrade,
        initialTruce: initialTruce,
      ),
    ),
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

InputDecoration _diplomacyField(String label) => InputDecoration(
  labelText: label,
  floatingLabelBehavior: FloatingLabelBehavior.always,
  filled: true,
  fillColor: AonwColorTokens.chipSurface.withAlpha(120),
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: AonwColorTokens.brand.withAlpha(104)),
  ),
);
