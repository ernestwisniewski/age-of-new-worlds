import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../application/city_state.dart';

enum CityText {
  title,
  foundingTitle,
  loading,
  owner,
  unknownOwner,
  completedStructures,
  noCompletedStructures,
  health,
  population,
  territory,
  foundingSelection,
  foundingConfirm,
  foundingCancel,
  foundingLocked,
  foundingIncomplete,
  executing,
  cityYield,
  food,
  production,
  gold,
  defense,
  perTurn,
  pinned,
  tilePinned,
  tileUnpinned,
  outputUnchanged,
  currentTileOutput,
  automatic,
  pinTiles,
  pinLimit,
  noTiles,
  finish,
  workedHexes,
  workedHexSelect,
  workedHexHint,
  expansion,
  expansionSelect,
  expansionHint,
  managementCancel,
}

final class CityCopy {
  const CityCopy._(this._l10n);

  factory CityCopy.of(BuildContext context) => CityCopy._(context.aonwL10n);

  final AonwLocalizations _l10n;

  String text(CityText key) => _l10n.cityText(key.name);

  String failure(CityFailureView failure) {
    final key = failure.rejectionCode?.name ?? failure.code.name;
    return _l10n.cityFailure(key);
  }
}
