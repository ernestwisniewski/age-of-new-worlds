import 'package:flutter/foundation.dart' show mergeSort;

import '../../diplomacy/presentation/diplomacy_contacts.dart';
import '../../diplomacy/presentation/withdrawal_promises.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';

final class EmpirePartner {
  const EmpirePartner._(this.contact, this.name, this.promises);

  final DiplomacyContact contact;
  final String? name;
  final List<DiplomaticMessageView> promises;

  int get count =>
      promises.length + contact.tradeCount + (contact.hasTruce ? 1 : 0);

  int? get firstDue => promises.firstOrNull?.promiseDueTurn;

  static List<EmpirePartner> _partners(
    PlayerMapView player,
    WithdrawalPromises pending,
  ) {
    final actor = player.actorPlayerId;
    final names = {
      for (final other in player.participants)
        if (other.name.trim().isNotEmpty) other.id: other.name,
    };
    final contacts = DiplomacyContact.summarize(
      player.diplomacy,
      actor,
      player.turn,
    );
    final partners = <EmpirePartner>[];
    for (final contact in contacts) {
      final promises = pending.forPartner(contact.id);
      if (promises.isEmpty && !contact.hasTreaty) continue;
      partners.add(EmpirePartner._(contact, names[contact.id], promises));
    }
    mergeSort(partners, compare: (a, b) => _byDue(a.firstDue, b.firstDue));
    return List.unmodifiable(partners);
  }

  static int _byDue(int? a, int? b) {
    if (a == null) return b == null ? 0 : 1;
    return b == null ? -1 : a.compareTo(b);
  }
}

typedef EmpireWithdrawal = ({
  EmpireUnitSummaryView unit,
  int due,
  List<String> cities,
});

/// Visible proximity is a warning, not a prediction of the engine's check
/// after movement. A promise remains in force from its due turn onward.
final class EmpireCommitments {
  const EmpireCommitments._(this.partners, this.withdrawals);

  final List<EmpirePartner> partners;
  final List<EmpireWithdrawal> withdrawals;

  int get count => partners.fold(0, (total, partner) => total + partner.count);
  bool get hasPromises => partners.any((p) => p.promises.isNotEmpty);

  factory EmpireCommitments.forPlayer(
    PlayerMapView player,
    EmpireOverviewView view,
  ) {
    if (!view.stamp.matches(player.stamp) ||
        player.diplomacy.relations.isEmpty) {
      return const EmpireCommitments._([], []);
    }
    final promises = WithdrawalPromises.forPlayer(player);
    final partners = EmpirePartner._partners(player, promises);
    if (promises.isEmpty) return EmpireCommitments._(partners, const []);

    final nearby = promises.near(
      (hex) =>
          player.fog.visibilityAt(hex) == MapFogVisibilityView.visible &&
          player.controlledUnitAt(hex) != null,
    );
    final rows = <EmpireWithdrawal>[];
    for (final row in view.units) {
      final unit = player.controlledUnitById(row.unitId);
      if (unit == null || unit.kind != row.kind) continue;
      final matches = nearby[unit.coordinate];
      if (matches == null) continue;
      rows.add((
        unit: row,
        due: matches.first.due,
        cities: List.unmodifiable(matches.map((city) => city.name)),
      ));
    }
    mergeSort(rows, compare: (a, b) => a.due.compareTo(b.due));
    return EmpireCommitments._(partners, List.unmodifiable(rows));
  }
}
