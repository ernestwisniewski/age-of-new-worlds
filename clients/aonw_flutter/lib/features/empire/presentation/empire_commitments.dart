import 'package:flutter/foundation.dart' show mergeSort;

import '../../diplomacy/presentation/diplomacy_contacts.dart';
import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../map/presentation/geometry/odd_q_flat_top_geometry.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';

/// The player who replied is the one who must stay away from the sender's
/// cities. The reply window can close long before a promise is checked.
final class EmpirePartner {
  const EmpirePartner._(this.contact, this.name, this.promises);

  final DiplomacyContact contact;
  final String? name;
  final List<DiplomaticMessageView> promises;

  int get count =>
      promises.length + contact.tradeCount + (contact.hasTruce ? 1 : 0);

  int? get firstDue => promises.firstOrNull?.promiseDueTurn;

  static List<EmpirePartner> _partners(PlayerMapView player) {
    final actor = player.actorPlayerId;
    final pending = _withdrawals(player);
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
      final promises = pending[contact.id] ?? <DiplomaticMessageView>[];
      if (promises.isEmpty && !contact.hasTreaty) continue;
      mergeSort(
        promises,
        compare: (a, b) => a.promiseDueTurn!.compareTo(b.promiseDueTurn!),
      );
      partners.add(
        EmpirePartner._(
          contact,
          names[contact.id],
          List.unmodifiable(promises),
        ),
      );
    }
    mergeSort(partners, compare: (a, b) => _byDue(a.firstDue, b.firstDue));
    return List.unmodifiable(partners);
  }

  static Map<String, List<DiplomaticMessageView>> _withdrawals(
    PlayerMapView player,
  ) {
    final pending = <String, List<DiplomaticMessageView>>{};
    for (final message in player.diplomacy.messages) {
      if (message.toPlayerId != player.actorPlayerId ||
          message.response != DiplomaticMessageResponseView.conciliatory ||
          !message.topic.involvesWithdrawal ||
          message.promiseDueTurn == null ||
          message.promiseBroken) {
        continue;
      }
      (pending[message.fromPlayerId] ??= []).add(message);
    }

    return pending;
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
    final partners = EmpirePartner._partners(player);
    final deadlines = {
      for (final partner in partners) partner.contact.id: ?partner.firstDue,
    };
    if (deadlines.isEmpty) return EmpireCommitments._(partners, const []);

    final nearby = _nearbyCities(player, deadlines);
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

  static Map<MapHexCoordinate, List<({int due, String name})>> _nearbyCities(
    PlayerMapView player,
    Map<String, int> deadlines,
  ) {
    final nearby = <MapHexCoordinate, List<({int due, String name})>>{};
    bool visible(MapHexCoordinate hex) =>
        player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;
    for (final city in player.cities) {
      final due = deadlines[city.ownerPlayerId];
      if (due == null || !visible(city.center)) continue;
      for (final hex in _area(city.center)) {
        if (!visible(hex) || player.controlledUnitAt(hex) == null) continue;
        (nearby[hex] ??= []).add((due: due, name: city.name));
      }
    }
    for (final cities in nearby.values) {
      mergeSort(cities, compare: (a, b) => a.due.compareTo(b.due));
    }
    return nearby;
  }

  // Include the center and both rings. Index each city once per hex, so a
  // stack or overlapping areas never duplicate a unit in the report.
  static Set<MapHexCoordinate> _area(MapHexCoordinate center) {
    final ring = AonwOddQFlatTopGeometry.adjacent(center);
    return {
      center,
      ...ring,
      for (final hex in ring) ...AonwOddQFlatTopGeometry.adjacent(hex),
    };
  }
}
