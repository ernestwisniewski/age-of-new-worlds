import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../application/research_state.dart';
import '../read_model/research_view.dart';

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

  String unlock(TechnologyUnlockView value) =>
      _l10n.researchUnlock(unlockCategory(value), unlockName(value));

  String unlockCategory(TechnologyUnlockView value) =>
      _l10n.presentationName(value.kind.name);

  String unlockName(TechnologyUnlockView value) => switch (value.kind) {
    TechnologyUnlockKindView.building ||
    TechnologyUnlockKindView.wonder => _l10n.cityContentName(value.target),
    TechnologyUnlockKindView.improvement ||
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
