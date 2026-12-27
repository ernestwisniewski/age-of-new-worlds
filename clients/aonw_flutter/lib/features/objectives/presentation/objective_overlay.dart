import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_frame.dart';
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
    required int mapTileCount,
    required ResearchOptionsView? research,
    required bool open,
    required ValueChanged<bool>? onOpenChanged,
  }) => ObjectiveOverlay(
    showOutcome: false,
    active: activeObjectives(
      player: player,
      sites: objectives,
      mapTileCount: mapTileCount,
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
        if (open && !blockingOutcome) _panel(context),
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

  Widget _panel(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final panel = MapGamepadRegion(
      section: MapHudSection.globalActions,
      priority: MapGamepadPriority.panel,
      onCancel: () => onOpenChanged?.call(false),
      child: _ObjectivePanel(
        active: active,
        objectives: objectives,
        progress: progress,
        guidance: guidance,
        playerNames: playerNames,
        onClose: () => onOpenChanged?.call(false),
      ),
    );
    if (active.isNotEmpty) return _suggestions(context, panel);
    final left = AonwHudSideMenuLayout.panelLeft(context);
    return Positioned(
      left: left,
      top: AonwHudSideMenuLayout.top(context),
      width: math.max(
        0,
        math.min(520, size.width - left - safe.right - AonwSpacing.md),
      ),
      bottom: AonwSpacing.md,
      child: SafeArea(child: panel),
    );
  }

  // Keep the side menu beside the rail and leave room for the action deck.
  Widget _suggestions(BuildContext context, Widget panel) {
    final size = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final width = size.width - safe.horizontal;
    final height = size.height - safe.vertical;
    final landscape = height < 520 && width > height;
    final portrait = width < 520 && height >= width;
    final margin = width < 700 || landscape ? 8.0 : 10.0;
    final left = AonwHudSideMenuLayout.panelLeft(context);
    final top = AonwHudSideMenuLayout.panelTop(context);
    final preferred = portrait
        ? 286.0
        : landscape
        ? 280.0
        : 292.0;
    final maxWidth = math.max(0.0, size.width - left - safe.right - margin);
    final cap = portrait ? 560.0 : 720.0;
    final reserve = landscape ? 92.0 : 188.0;
    final available = size.height - safe.bottom - top;
    final maxHeight = math.max(112.0, math.min(cap, available - reserve));
    return Positioned(
      left: left,
      top: top,
      width: math.min(preferred, maxWidth),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: math.max(
            0,
            math.min(maxHeight, available - AonwSpacing.md),
          ),
        ),
        child: panel,
      ),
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
        badgeLabel:
            AonwHudFrame.reservesMenu(context) &&
                signal.tone == AonwHudBadgeTone.count
            ? null
            : signal.label,
        onPressed: onOpenChanged == null ? null : () => onOpenChanged!(!open),
        active: open,
        icon: const Icon(Icons.flag),
        mapIcon: AonwToolbarIconData.flag,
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
    final list = CustomScrollView(
      key: const ValueKey('objective-list'),
      shrinkWrap: active.isNotEmpty,
      slivers: [
        SliverToBoxAdapter(child: _summary(l10n)),
        if (objectives.isNotEmpty)
          SliverList.builder(
            itemCount: objectives.length,
            itemBuilder: (context, index) => ObjectiveCard(
              objective: objectives[index],
              progress: progress
                  .where((value) => value.objectiveId == objectives[index].id)
                  .firstOrNull,
              playerNames: playerNames,
            ),
          )
        else if (active.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text(l10n.objectivesEmpty)),
          ),
      ],
    );
    if (active.isEmpty) {
      return AonwPanel(
        opaque: true,
        semanticLabel: l10n.objectivesTitle,
        maxWidth: 520,
        child: list,
      );
    }
    return AonwHudSurface(
      key: const ValueKey('active-objectives-panel'),
      semanticLabel: l10n.objectivesPanelTitle,
      background: AonwColorTokens.background,
      padding: const EdgeInsets.fromLTRB(13, 1, 13, 13),
      child: list,
    );
  }

  Widget _summary(AonwLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _header(l10n),
      if (active.isNotEmpty) ...[
        ActiveObjectiveOverview(objective: active.first),
        const SizedBox(height: 10),
        for (final (index, item) in active.indexed) ...[
          if (index != 0) const SizedBox(height: 7),
          ActiveObjectiveRow(
            key: ValueKey(('active-objective', item.task)),
            objective: item,
          ),
        ],
      ],
      if (active.isEmpty ||
          guidance.goal != VictoryGoalView.none ||
          guidance.threat != null) ...[
        const SizedBox(height: 10),
        VictoryGuidanceCard(guidance: guidance, playerNames: playerNames),
      ],
      if (active.isEmpty || objectives.isNotEmpty) ...[
        const SizedBox(height: AonwSpacing.md),
        Text(
          l10n.objectivesAuthoredRules,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.textMuted,
          ),
        ),
        const SizedBox(height: AonwSpacing.sm),
      ],
    ],
  );

  Widget _header(AonwLocalizations l10n) => Row(
    children: [
      Expanded(
        child: AonwModalHeading(
          label: active.isEmpty
              ? l10n.objectivesTitle
              : l10n.objectivesPanelTitle,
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
          minimumSize: active.isEmpty ? null : const Size.square(44),
          tapTargetSize: active.isEmpty
              ? null
              : MaterialTapTargetSize.shrinkWrap,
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
