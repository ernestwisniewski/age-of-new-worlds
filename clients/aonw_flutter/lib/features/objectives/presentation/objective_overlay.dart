import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_panel.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../map/read_model/player_victory_view.dart';
import '../../research/read_model/research_view.dart';
import '../../turns/read_model/recipient_turn_view.dart';

import '../read_model/active_objectives.dart';
import 'active_objective_row.dart';
import 'match_outcome_overlay.dart';
import 'objective_card.dart';
import 'victory_guidance_card.dart';

final class ObjectiveOverlay extends StatelessWidget {
  const ObjectiveOverlay({
    required this.objectives,
    required this.progress,
    required this.guidance,
    required this.playerNames,
    required this.outcome,
    required this.open,
    required this.onOpenChanged,
    this.showOutcome = true,
    this.active = const [],
    super.key,
  });

  factory ObjectiveOverlay.forPlayer({
    required PlayerMapView player,
    required List<MapObjectiveView> objectives,
    required ResearchOptionsView? research,
    required bool open,
    required ValueChanged<bool>? onOpenChanged,
  }) => ObjectiveOverlay(
    showOutcome: false,
    active: activeObjectives(
      player: player,
      sites: objectives,
      research: research,
    ),
    objectives: objectives,
    progress: player.victory.mapObjectives,
    guidance: player.victory.guidance,
    playerNames: {for (final p in player.participants) p.id: p.name},
    outcome: player.turnView.outcome,
    open: open,
    onOpenChanged: onOpenChanged,
  );

  final List<ActiveObjective> active;
  final List<MapObjectiveView> objectives;
  final List<MapObjectiveProgressView> progress;
  final VictoryGuidanceView guidance;
  final Map<String, String> playerNames;
  final GameOutcomeView outcome;
  final bool open;
  final bool showOutcome;
  final ValueChanged<bool>? onOpenChanged;

  @override
  Widget build(BuildContext context) {
    final blockingOutcome = showOutcome && outcome.isTerminal;
    return Stack(
      children: [
        if (!blockingOutcome) _trigger(context),
        if (open && !blockingOutcome)
          Positioned(
            top: AonwHudSideMenuLayout.top(context),
            left: AonwHudSideMenuLayout.panelLeft(context),
            bottom: AonwSpacing.md,
            width: math.max(
              0,
              math.min(
                520,
                MediaQuery.sizeOf(context).width -
                    MediaQuery.paddingOf(context).right -
                    AonwHudSideMenuLayout.panelLeft(context) -
                    AonwSpacing.md,
              ),
            ),
            child: MapGamepadRegion(
              section: MapHudSection.globalActions,
              priority: MapGamepadPriority.panel,
              onCancel: () => onOpenChanged?.call(false),
              child: SafeArea(
                child: _ObjectivePanel(
                  active: active,
                  objectives: objectives,
                  progress: progress,
                  guidance: guidance,
                  playerNames: playerNames,
                  onClose: () => onOpenChanged?.call(false),
                ),
              ),
            ),
          ),
        if (blockingOutcome)
          Positioned.fill(
            child: MatchOutcomeOverlay(
              outcome: outcome,
              playerNames: playerNames,
            ),
          ),
      ],
    );
  }

  Widget _trigger(BuildContext context) {
    final signal = objectiveSignal(context.aonwL10n, active, open: open);
    return Positioned(
      top: AonwHudSideMenuLayout.actionTop(
        context,
        AonwHudSideAction.objectives,
      ),
      left: AonwHudSideMenuLayout.actionLeft(
        context,
        AonwHudSideAction.objectives,
      ),
      child: AonwHudIconButton(
        key: const ValueKey('open-objectives'),
        tooltip: signal.tooltip,
        badgeTone: signal.tone,
        badgeLabel: signal.label,
        onPressed: onOpenChanged == null ? null : () => onOpenChanged!(!open),
        active: open,
        icon: const Icon(Icons.flag),
        mapIcon: AonwToolbarIconData.checkCircle,
      ),
    );
  }
}

final class _ObjectivePanel extends StatelessWidget {
  const _ObjectivePanel({
    required this.active,
    required this.objectives,
    required this.progress,
    required this.guidance,
    required this.playerNames,
    required this.onClose,
  });

  final List<ActiveObjective> active;
  final List<MapObjectiveView> objectives;
  final List<MapObjectiveProgressView> progress;
  final VictoryGuidanceView guidance;
  final Map<String, String> playerNames;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return AonwPanel(
      opaque: true,
      semanticLabel: l10n.objectivesTitle,
      maxWidth: 520,
      child: CustomScrollView(
        key: const ValueKey('objective-list'),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(l10n),
                const SizedBox(height: 10),
                for (final (index, item) in active.indexed)
                  ActiveObjectiveRow(
                    key: ValueKey(('active-objective', item.task)),
                    objective: item,
                    highlighted: index == 0,
                  ),
                VictoryGuidanceCard(
                  guidance: guidance,
                  playerNames: playerNames,
                ),
                const SizedBox(height: AonwSpacing.md),
                Text(
                  l10n.objectivesAuthoredRules,
                  style: AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.textMuted,
                  ),
                ),
                const SizedBox(height: AonwSpacing.sm),
              ],
            ),
          ),
          if (objectives.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(l10n.objectivesEmpty)),
            )
          else
            SliverList.builder(
              itemCount: objectives.length,
              itemBuilder: (context, index) => ObjectiveCard(
                objective: objectives[index],
                progress: progress
                    .where((value) => value.objectiveId == objectives[index].id)
                    .firstOrNull,
                playerNames: playerNames,
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(AonwLocalizations l10n) => Row(
    children: [
      Expanded(
        child: AonwModalHeading(
          label: l10n.objectivesTitle,
          accent: AonwColorTokens.brand,
          compact: true,
          wrap: true,
        ),
      ),
      IconButton(
        key: const ValueKey('close-objectives'),
        tooltip: l10n.closeObjectives,
        onPressed: onClose,
        style: IconButton.styleFrom(
          backgroundColor: Colors.transparent,
          side: BorderSide.none,
        ),
        icon: const AonwToolbarIcon(
          AonwToolbarIconData.close,
          size: 18,
          color: AonwColorTokens.brand,
        ),
      ),
    ],
  );
}
