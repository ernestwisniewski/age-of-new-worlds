import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/research_state.dart';
import '../read_model/research_view.dart';

part 'technology_rules_copy.dart';

enum ResearchText {
  title,
  recommendations,
  open,
  close,
  loading,
  retry,
  selecting,
  selectionRequired,
  sciencePerTurn,
  overflow,
  active,
  none,
  cost,
  progress,
  boost,
  prerequisites,
  blockedBy,
  unlocks,
  choose,
  tree,
  catalog,
  backToTree,
  treeUnavailable,
}

final class ResearchCopy {
  const ResearchCopy._(this._l10n);

  factory ResearchCopy.of(BuildContext context) =>
      ResearchCopy._(context.aonwL10n);

  final AonwLocalizations _l10n;

  String text(ResearchText key) => _l10n.researchText(key.name);

  String discount(int basisPoints) {
    final value = NumberFormat(
      '0.##',
      _l10n.localeName,
    ).format(basisPoints / 100);
    return '$value%';
  }

  String get details => _l10n.researchDetails;

  String get locateActive => _l10n.researchLocateActive;

  String get locateSelection => _l10n.researchLocateSelection;

  String recommendationReason(ResearchRecommendationReasonView reason) =>
      _l10n.researchRecommendationReason(reason.name);

  String recommendationRank(int rank) => _l10n.researchRecommendationRank(rank);

  String recommendationTurns(int turns) =>
      _l10n.researchRecommendationTurns(turns);

  String technology(TechnologyIdView value) => _l10n.technologyName(value.name);

  String description(TechnologyIdView value) =>
      _l10n.technologyDescription(value.name);

  String availability(TechnologyAvailabilityView value) =>
      _l10n.researchAvailability(value.name);

  String unlock(TechnologyUnlockView value) => _l10n.researchUnlock(
    _l10n.presentationName(value.kind.name),
    unlockName(value),
  );

  String unlockCategory(TechnologyUnlockView value) => switch (value.kind) {
    TechnologyUnlockKindView.building => _l10n.productionCategoryBuilding,
    TechnologyUnlockKindView.unit => _l10n.productionCategoryUnit,
    TechnologyUnlockKindView.wonder => _l10n.productionCategoryWonder,
    TechnologyUnlockKindView.improvement =>
      _l10n.technologyUnlockFieldImprovementCategory,
    TechnologyUnlockKindView.resourceVisibility => _l10n.presentationName(
      value.kind.name,
    ),
  };

  String unlockName(TechnologyUnlockView value) => switch (value.kind) {
    TechnologyUnlockKindView.building ||
    TechnologyUnlockKindView.wonder => _l10n.cityContentName(value.target),
    TechnologyUnlockKindView.improvement => _l10n.researchImprovementName(
      value.target,
    ),
    TechnologyUnlockKindView.resourceVisibility ||
    TechnologyUnlockKindView.unit => _l10n.presentationName(value.target),
  };

  String unlockSource(TechnologyIdView technology) =>
      _l10n.researchUnlockSource(this.technology(technology));

  String unlockDescription(TechnologyUnlockView value) => switch (value.kind) {
    TechnologyUnlockKindView.building => _l10n.productionBuildingDescription(
      value.target,
    ),
    TechnologyUnlockKindView.unit => _l10n.productionUnitDescription(
      value.target,
    ),
    TechnologyUnlockKindView.wonder => _l10n.productionWonderDescription(
      value.target,
    ),
    TechnologyUnlockKindView.improvement ||
    TechnologyUnlockKindView.resourceVisibility => '',
  };

  String failure(ResearchFailureView failure) {
    final key = failure.rejectionCode?.name ?? failure.code.name;
    return _l10n.researchFailure(key);
  }
}

extension ResearchDetailCopy on ResearchCopy {
  String get progress => _l10n.technologyDetailsProgress;
  String get requirements => _l10n.technologyDetailsPrerequisites;
  String get unlocks => _l10n.technologyDetailsUnlocks;
  String get noUnlocks => _l10n.technologyUnlocksNone;
  String get noProgress => _l10n.turnEtaNoProgress;

  String requirementsLabel(ResearchOptionView option) =>
      option.prerequisites.isEmpty
      ? _l10n.technologyPrerequisitesNone
      : option.prerequisites.map(technology).join(', ');

  String? blockedLabel(ResearchOptionView option) => option.blockedBy.isEmpty
      ? null
      : _l10n.technologyBlockedBy(option.blockedBy.map(technology).join(', '));

  String? turnsLabel(ResearchOptionView option) =>
      switch (option.turnsRemaining) {
        null => null,
        <= 0 => _l10n.commonReady.toLowerCase(),
        final turns => _l10n.turnCountLabel(turns),
      };

  String stateLabel(ResearchOptionView option) => switch (option.availability) {
    TechnologyAvailabilityView.unlocked => _l10n.technologyStateCompleted,
    TechnologyAvailabilityView.active =>
      turnsLabel(option) ?? _l10n.technologyStateInProgress,
    TechnologyAvailabilityView.available =>
      turnsLabel(option) ?? _l10n.technologyStateAvailable,
    TechnologyAvailabilityView.lockedByTechnology ||
    TechnologyAvailabilityView.lockedByPrerequisites =>
      blockedLabel(option) ??
          (option.prerequisites.isEmpty
              ? availability(option.availability)
              : _l10n.requirementTechnologyName(requirementsLabel(option))),
  };
}

extension ResearchBrowserCopy on ResearchCopy {
  String get treeTitle => _l10n.technologyTreeTitle;
  String get fullTree => _l10n.technologyFullTreeTitle;
  String get recommendedResearch => _l10n.technologyRecommendationsTitle;
  String get backToRecommendations => _l10n.technologyRecommendationsBackAction;
  String get reasonHeading => _l10n.technologyRecommendationReasonSection;
  String get unlockEffect => _l10n.technologyUnlockEffect;
  String showTree(int count) => _l10n.technologyShowTreeCountAction(count);

  String researchAction(ResearchOptionView option) =>
      switch (option.availability) {
        TechnologyAvailabilityView.unlocked => _l10n.technologyButtonResearched,
        TechnologyAvailabilityView.active => _l10n.technologyButtonActive,
        TechnologyAvailabilityView.available => _l10n.technologyButtonResearch,
        TechnologyAvailabilityView.lockedByTechnology ||
        TechnologyAvailabilityView.lockedByPrerequisites =>
          _l10n.technologyButtonLocked,
      };
}
