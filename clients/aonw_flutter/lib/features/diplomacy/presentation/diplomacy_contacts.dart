import 'dart:math' show min;

import 'package:flutter/foundation.dart' show mergeSort;

import '../read_model/diplomacy_view.dart';

/// One discovered contact, summarized from the recipient's current projection.
final class DiplomacyContact {
  const DiplomacyContact._({
    required this.relation,
    required this.replyCount,
    required this.replyDeadline,
    required this.tradeCount,
    required this.tradeTurns,
    required this.hasTruce,
    required this.trades,
  });

  final DiplomaticRelationView relation;
  final int replyCount;
  final int? replyDeadline;
  final int tradeCount;
  final int? tradeTurns;
  final bool hasTruce;
  final List<ResourceTradeAgreementView> trades;

  bool get hasTreaty => hasTruce || tradeCount > 0;

  String get id => relation.counterpartPlayerId;
  bool get atWar => relation.status == DiplomaticRelationStatusView.war;

  static List<DiplomacyContact> summarize(
    DiplomacyView view,
    String actorPlayerId,
    int? currentTurn,
  ) {
    final contacts = <String, _ContactActivity>{};
    for (final relation in view.relations) {
      final id = relation.counterpartPlayerId;
      if (id == actorPlayerId) continue;
      contacts.putIfAbsent(id, () => _ContactActivity(relation));
    }

    _collectReplies(view, actorPlayerId, currentTurn, contacts);
    for (final trade in view.resourceTradeAgreements) {
      if (trade.exporterPlayerId == actorPlayerId) {
        contacts[trade.importerPlayerId]?.addTrade(trade);
      } else if (trade.importerPlayerId == actorPlayerId) {
        contacts[trade.exporterPlayerId]?.addTrade(trade);
      }
    }

    final rows = [
      for (final entry in contacts.values) entry.build(currentTurn),
    ];
    // Stable sort preserves projection order for contacts with equal urgency.
    mergeSort(rows, compare: _compare);
    return List.unmodifiable(rows);
  }

  static void _collectReplies(
    DiplomacyView view,
    String actorPlayerId,
    int? currentTurn,
    Map<String, _ContactActivity> contacts,
  ) {
    for (final proposal in view.proposals) {
      if (proposal.canReply(actorPlayerId, currentTurn)) {
        contacts[proposal.fromPlayerId]?.addReply(proposal.expiresOnTurn);
      }
    }
    for (final message in view.messages) {
      if (message.canReply(actorPlayerId, currentTurn)) {
        contacts[message.fromPlayerId]?.addReply(message.expiresOnTurn);
      }
    }
  }

  int get _priority {
    if (replyDeadline != null) return 0;
    if (atWar) return 1;
    if (hasTreaty) return 2;
    return 3;
  }

  static int _compare(DiplomacyContact first, DiplomacyContact second) {
    final priority = first._priority.compareTo(second._priority);
    if (priority != 0) return priority;
    return (first.replyDeadline ?? 0).compareTo(second.replyDeadline ?? 0);
  }
}

final class _ContactActivity {
  _ContactActivity(this.relation);

  final DiplomaticRelationView relation;
  final _exchanges = <String>{};
  int _replies = 0;
  int? _deadline;
  int _trades = 0;
  final _deliveries = <ResourceTradeAgreementView>[];
  int? _turns;

  void addReply(int expiry) {
    _replies++;
    _deadline = min(_deadline ?? expiry, expiry);
  }

  void addTrade(ResourceTradeAgreementView trade) {
    final remaining = trade.remainingTurns;
    if (remaining <= 0) return;
    _deliveries.add(trade);
    // Reciprocal exchanges project one leg in each direction.
    final exchange = trade.exchangeGroupId;
    if (exchange == null || _exchanges.add(exchange)) _trades++;
    _turns = min(_turns ?? remaining, remaining);
  }

  DiplomacyContact build(int? currentTurn) {
    final expiry = relation.statusExpiresOnTurn;
    final truce =
        relation.status == DiplomaticRelationStatusView.truce &&
        (expiry == null || currentTurn == null || currentTurn < expiry);
    return DiplomacyContact._(
      relation: relation,
      replyCount: _replies,
      replyDeadline: _deadline,
      tradeCount: _trades,
      tradeTurns: _turns,
      hasTruce: truce,
      trades: List.unmodifiable(_deliveries),
    );
  }
}
