import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/artifact_state.dart';
import '../read_model/artifact_view.dart';

enum ArtifactText {
  title,
  executing,
  startExcavation,
  storeInCity,
  trade,
  targetPlayer,
  offeredGold,
  onMap,
  carried,
  stored,
  excavation,
  turnsRemaining,
  excavateStep,
  carryStep,
  storeStep,
  bonus,
  distinct,
  unknownUnit,
  unknownCity,
}

final class ArtifactCopy {
  const ArtifactCopy._(this._l10n);

  factory ArtifactCopy.of(BuildContext context) =>
      ArtifactCopy._(context.aonwL10n);

  final AonwLocalizations _l10n;

  String text(ArtifactText key) => _l10n.artifactText(key.name);

  String get excavateLabel => _l10n.selectionAction('excavate');
  String get storeLabel => _l10n.selectionAction('store');

  String participant(String id, Map<String, String> names) =>
      _nameOr(names[id], _l10n.undisclosedParticipant);

  String _nameOr(String? name, String fallback) =>
      name == null || name.trim().isEmpty ? fallback : name;

  String artifactName(WorldArtifactKindView kind) =>
      _l10n.artifactName(kind.name);

  String location(ArtifactLocationView location, PlayerMapView player) =>
      switch (location) {
        MapArtifactLocationView() => _l10n.artifactOnMap,
        CarriedArtifactLocationView(:final unitId) => _l10n.artifactCarriedBy(
          _unitName(player, unitId),
        ),
        StoredArtifactLocationView(:final cityId) => _l10n.artifactStoredIn(
          _nameOr(
            player.cityById(cityId)?.name,
            text(ArtifactText.unknownCity),
          ),
        ),
        ExcavationArtifactLocationView(:final remainingTurns) =>
          _l10n.artifactExcavation(remainingTurns),
      };

  String _unitName(PlayerMapView player, String unitId) {
    final unit = player.visibleUnitById(unitId);
    return unit == null
        ? text(ArtifactText.unknownUnit)
        : _l10n.presentationName(unit.kind.name);
  }

  String failure(ArtifactFailureView failure) {
    final key = failure.rejectionCode?.name ?? failure.code.name;
    return _l10n.artifactFailure(key);
  }
}
