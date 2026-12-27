import 'dart:collection';

import '../../map/read_model/player_map_view.dart';
import '../read_model/diplomacy_notice_view.dart';

/// Local acknowledgements for incoming decisions still open on this turn.
final class DiplomacyNoticeInbox {
  Object? _session;
  (String, String, String)? _recipient;
  int? _revision;
  final _hiddenEncounters = <(String, String, String)>{};
  final _dismissed = <Object>{};
  List<DiplomacyNoticeView> _pending = const [];
  bool minimized = false;
  bool _quietEvents = false;
  DiplomacyNoticeView? get current => _pending.firstOrNull;
  int get count => _pending.length;

  void observe(
    PlayerMapView player, {
    required Object session,
    required bool enabled,
    bool quietEvents = false,
  }) {
    final recipient = (
      player.actorPlayerId,
      player.stamp.mapHash,
      player.stamp.rulesetHash,
    );
    final reset =
        !identical(_session, session) ||
        _revision != null && player.stamp.revision < _revision!;
    if (reset) _hiddenEncounters.clear();
    if (reset || _recipient != recipient) {
      _dismissed.clear();
      _pending = const [];
      minimized = false;
    }
    _quietEvents = quietEvents;
    _session = session;
    _recipient = recipient;
    _revision = player.stamp.revision;
    _refresh(enabled ? _incoming(player, _quietEvents) : const []);
  }

  void _refresh(List<DiplomacyNoticeView> available) {
    _dismissed.retainAll(available.map((notice) => notice.identity));
    final previous = current?.identity;
    final hideEncounters = _hiddenEncounters.contains(_recipient);
    _pending = [
      for (final notice in available)
        if (!_dismissed.contains(notice.identity) &&
            (!hideEncounters || !notice.isEncounter))
          notice,
    ];
    if (current?.identity != previous) _presentCurrent();
  }

  void dismiss({bool hideEncounters = false}) {
    final notice = current;
    if (notice == null) return;
    _dismissed.add(notice.identity);
    if (hideEncounters && notice.isEncounter) {
      _hiddenEncounters.add(_recipient!);
      _pending = _pending.where((item) => !item.isEncounter).toList();
    } else {
      _pending = _pending.skip(1).toList(growable: false);
    }
    _presentCurrent();
  }

  void _presentCurrent() {
    minimized = _quietEvents && current is DiplomaticEventNoticeView;
  }
}

List<DiplomacyNoticeView> _incoming(PlayerMapView player, bool quietEvents) {
  // Retain projection order for ties, with proposals before messages.
  final due = SplayTreeMap<int, List<DiplomacyNoticeView>>();
  for (final proposal in player.diplomacy.proposals) {
    if (proposal.canReply(player.actorPlayerId, player.turn)) {
      (due[proposal.expiresOnTurn] ??= []).add(
        DiplomaticProposalNoticeView(proposal),
      );
    }
  }
  for (final message in player.diplomacy.messages) {
    if (message.canReply(player.actorPlayerId, player.turn)) {
      (due[message.expiresOnTurn] ??= []).add(
        DiplomaticMessageNoticeView(message),
      );
    }
  }
  final events = player.recentDiplomacyEvents.map(
    DiplomaticEventNoticeView.new,
  );
  return [
    if (!quietEvents) ...events,
    for (final decisions in due.values) ...decisions,
    if (quietEvents) ...events,
  ];
}
