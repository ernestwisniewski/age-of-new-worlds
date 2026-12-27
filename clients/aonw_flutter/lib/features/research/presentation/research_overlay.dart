import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../onboarding/presentation/first_turn_guide_targets.dart';
import '../application/research_state.dart';
import '../read_model/research_recommendation_cards.dart';
import '../read_model/research_view.dart';
import 'research_browser.dart';
import 'research_copy.dart';
import 'research_info_badge.dart';
import 'research_navigation.dart';
import 'research_unlock_inspector.dart';
import 'research_unlock_list.dart';

part 'research_catalog.dart';
part 'research_header.dart';
part 'research_panel.dart';
part 'research_overlay_panel.dart';
part 'research_recommendations.dart';
part 'research_recommendation_card.dart';
part 'technology_card_content.dart';
part 'technology_option_card.dart';

final class ResearchOverlay extends StatelessWidget {
  const ResearchOverlay({
    required this.state,
    required this.selectionRequired,
    required this.open,
    required this.onOpenChanged,
    required this.onSelect,
    required this.onRetry,
    this.initialTechnology,
    this.trailingReserve = 0,
    this.readOnly = false,
    this.turnCommand,
    this.returnButton,
    super.key,
  });

  final bool readOnly;

  /// Opens details once when the panel is mounted. Never selects research.
  final TechnologyIdView? initialTechnology;
  final ResearchState state;
  final bool selectionRequired;
  final bool open;
  final ValueChanged<bool>? onOpenChanged;
  final ValueChanged<TechnologyIdView> onSelect;
  final VoidCallback onRetry;
  final double trailingReserve;
  final Widget? turnCommand;
  final Widget? returnButton;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final copy = ResearchCopy.of(context);
      return Stack(
        children: [
          _trigger(context, copy, open),
          if (open) _openPanel(context, constraints, copy),
        ],
      );
    },
  );

  Widget _trigger(
    BuildContext context,
    ResearchCopy copy,
    bool open,
  ) => Positioned(
    top: AonwHudSideMenuLayout.actionTop(context, AonwHudSideAction.research),
    left: AonwHudSideMenuLayout.actionLeft(context, AonwHudSideAction.research),
    child: FirstTurnGuideTarget(
      anchor: FirstTurnGuideAnchor.research,
      child: AonwHudIconButton(
        key: const ValueKey('open-research'),
        tooltip: copy.text(ResearchText.open),
        onPressed: onOpenChanged == null ? null : () => onOpenChanged!(!open),
        active: open,
        icon: const Icon(Icons.science),
        mapIcon: AonwToolbarIconData.science,
      ),
    ),
  );
}

const _science = AonwColorTokens.scienceAccent;

double _panelMargin(double width) => math.max(12, (width - 980) / 2);
