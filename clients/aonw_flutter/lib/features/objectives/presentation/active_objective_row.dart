import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../read_model/active_objectives.dart';

typedef ObjectiveSignal = ({
  String? label,
  AonwHudBadgeTone tone,
  String tooltip,
});

ObjectiveSignal objectiveSignal(
  AonwLocalizations l10n,
  List<ActiveObjective> active, {
  required bool open,
}) {
  final first = active.firstOrNull;
  if (first == null) {
    return (
      label: null,
      tone: AonwHudBadgeTone.count,
      tooltip: l10n.openObjectives,
    );
  }
  final (tone, label, descriptor) = switch (first.task) {
    ObjectiveTask.holdScoreLead => (
      AonwHudBadgeTone.score,
      l10n.objectivesMenuBadgeScore,
      l10n.objectivesMenuDescriptorScoreLead,
    ),
    ObjectiveTask.overtakeScoreLeader => (
      AonwHudBadgeTone.score,
      l10n.objectivesMenuBadgeScore,
      l10n.objectivesMenuDescriptorScorePressure,
    ),
    ObjectiveTask.holdDomination => (
      AonwHudBadgeTone.domination,
      l10n.objectivesMenuBadgeDomination,
      l10n.objectivesMenuDescriptorDomination,
    ),
    ObjectiveTask.breakDominationHold => (
      AonwHudBadgeTone.domination,
      l10n.objectivesMenuBadgeDomination,
      l10n.objectivesMenuDescriptorDominationThreat,
    ),
    _ => (
      AonwHudBadgeTone.count,
      '${active.length}',
      l10n.objectivesMenuDescriptorActiveObjective,
    ),
  };
  return (
    label: label,
    tone: tone,
    tooltip: l10n.objectivesMenuTooltip(
      open ? l10n.objectivesMenuClosePrefix : l10n.objectivesMenuOpenPrefix,
      descriptor,
      _styles[first.task]!.title(l10n),
      first.progress,
      l10n.objectivesMenuCount(active.length),
    ),
  );
}

final class ActiveObjectiveRow extends StatelessWidget {
  const ActiveObjectiveRow({
    required this.objective,
    this.highlighted = false,
    super.key,
  });

  final ActiveObjective objective;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final style = _styles[objective.task]!;
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      decoration: highlighted
          ? BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: style.color.withAlpha(88)),
              ),
            )
          : BoxDecoration(
              color: AonwColorTokens.surface.withAlpha(150),
              borderRadius: BorderRadius.circular(AonwRadii.panel),
            ),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: style.color.withAlpha(26),
              border: Border.all(color: style.color.withAlpha(92)),
              borderRadius: BorderRadius.circular(AonwRadii.panel),
            ),
            alignment: Alignment.center,
            child: AonwToolbarIcon(style.icon, size: 18, color: style.color),
          ),
          const SizedBox(width: 8),
          Expanded(child: _content(context.aonwL10n, style)),
        ],
      ),
    );
  }

  Widget _content(AonwLocalizations l10n, _Style style) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Text(
            style.title(l10n),
            style: AonwTextStyles.bodyStrong.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            objective.progress,
            style: AonwTextStyles.toolbarLabel.copyWith(
              color: style.color,
              fontSize: 9,
            ),
          ),
        ],
      ),
      const SizedBox(height: 5),
      LinearProgressIndicator(
        value: (objective.current / objective.target).clamp(0, 1),
        minHeight: 4,
        borderRadius: BorderRadius.circular(2),
        backgroundColor: AonwColorTokens.chipSurfaceDim.withAlpha(132),
        color: style.color,
      ),
      const SizedBox(height: 5),
      Text(
        style.hint(l10n),
        style: AonwTextStyles.bodySmall.copyWith(fontSize: 10, height: 1.15),
      ),
    ],
  );
}

final class _Style {
  const _Style(this.icon, this.color, this.title, this.hint);

  final AonwToolbarIconData icon;
  final Color color;
  final String Function(AonwLocalizations) title;
  final String Function(AonwLocalizations) hint;
}

const _exploration = Color(0xFFB7D47D);

final _styles = <ObjectiveTask, _Style>{
  ObjectiveTask.chooseResearch: _Style(
    AonwToolbarIconData.science,
    AonwColorTokens.scienceAccent,
    (l) => l.objectiveChooseResearchTitle,
    (l) => l.objectiveChooseResearchHint,
  ),
  ObjectiveTask.foundCapital: _Style(
    AonwToolbarIconData.foundCity,
    AonwColorTokens.brand,
    (l) => l.objectiveFoundCapitalTitle,
    (l) => l.objectiveFoundCapitalHint,
  ),
  ObjectiveTask.exploreNearby: _Style(
    AonwToolbarIconData.visibility,
    _exploration,
    (l) => l.objectiveExploreNearbyTitle,
    (l) => l.objectiveExploreNearbyHint,
  ),
  ObjectiveTask.queueWorker: _Style(
    AonwToolbarIconData.production,
    AonwColorTokens.resourcesAccent,
    (l) => l.objectiveQueueWorkerTitle,
    (l) => l.objectiveQueueWorkerHint,
  ),
  ObjectiveTask.improveFirstHex: _Style(
    AonwToolbarIconData.improvement,
    AonwColorTokens.resourcesAccent,
    (l) => l.objectiveImproveFirstHexTitle,
    (l) => l.objectiveImproveFirstHexHint,
  ),
  ObjectiveTask.foundSecondCity: _Style(
    AonwToolbarIconData.cityFilled,
    AonwColorTokens.brand,
    (l) => l.objectiveFoundSecondCityTitle,
    (l) => l.objectiveFoundSecondCityHint,
  ),
  ObjectiveTask.buildFirstBuilding: _Style(
    AonwToolbarIconData.production,
    AonwColorTokens.resourcesAccent,
    (l) => l.objectiveBuildFirstBuildingTitle,
    (l) => l.objectiveBuildFirstBuildingHint,
  ),
  ObjectiveTask.improveThreeHexes: _Style(
    AonwToolbarIconData.resources,
    AonwColorTokens.resourcesAccent,
    (l) => l.objectiveImproveThreeHexesTitle,
    (l) => l.objectiveImproveThreeHexesHint,
  ),
  ObjectiveTask.foundThirdCity: _Style(
    AonwToolbarIconData.cityFilled,
    AonwColorTokens.brand,
    (l) => l.objectiveFoundThirdCityTitle,
    (l) => l.objectiveFoundThirdCityHint,
  ),
  ObjectiveTask.exploreRegion: _Style(
    AonwToolbarIconData.visibility,
    _exploration,
    (l) => l.objectiveExploreRegionTitle,
    (l) => l.objectiveExploreRegionHint,
  ),
  ObjectiveTask.buildCombatForce: _Style(
    AonwToolbarIconData.attack,
    AonwColorTokens.brand,
    (l) => l.objectiveBuildCombatForceTitle,
    (l) => l.objectiveBuildCombatForceHint,
  ),
  ObjectiveTask.raiseStability: _Style(
    AonwToolbarIconData.defense,
    AonwColorTokens.resourcesAccent,
    (l) => l.objectiveRaiseStabilityTitle,
    (l) => l.objectiveRaiseStabilityHint,
  ),
  ObjectiveTask.holdDomination: _Style(
    AonwToolbarIconData.checkCircle,
    AonwColorTokens.success,
    (l) => l.objectiveHoldDominationTitle,
    (l) => l.objectiveHoldDominationHint,
  ),
  ObjectiveTask.breakDominationHold: _Style(
    AonwToolbarIconData.warning,
    AonwColorTokens.warning,
    (l) => l.objectiveBreakDominationHoldTitle,
    (l) => l.objectiveBreakDominationHoldHint,
  ),
  ObjectiveTask.holdScoreLead: _Style(
    AonwToolbarIconData.checkCircle,
    AonwColorTokens.success,
    (l) => l.objectiveHoldScoreLeadTitle,
    (l) => l.objectiveHoldScoreLeadHint,
  ),
  ObjectiveTask.overtakeScoreLeader: _Style(
    AonwToolbarIconData.stats,
    AonwColorTokens.warning,
    (l) => l.objectiveOvertakeScoreLeaderTitle,
    (l) => l.objectiveOvertakeScoreLeaderHint,
  ),
  ObjectiveTask.secureMapObjective: _Style(
    AonwToolbarIconData.checkCircle,
    AonwColorTokens.success,
    (l) => l.objectiveSecureMapObjectiveTitle,
    (l) => l.objectiveSecureMapObjectiveHint,
  ),
  ObjectiveTask.breakMapObjectiveHold: _Style(
    AonwToolbarIconData.warning,
    AonwColorTokens.warning,
    (l) => l.objectiveBreakMapObjectiveHoldTitle,
    (l) => l.objectiveBreakMapObjectiveHoldHint,
  ),
};
