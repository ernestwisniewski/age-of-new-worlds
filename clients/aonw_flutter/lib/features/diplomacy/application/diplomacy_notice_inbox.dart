import '../../map/read_model/player_map_view.dart';
import '../read_model/diplomacy_notice_view.dart';

/// Local presentation acknowledgements. Rust supplies pending proposals and
/// message response availability, including expiry at the canonical turn.
final class DiplomacyNoticeInbox {
  Object? _session;
  (String, String, String)? _recipient;
  int? _revision;
  final _hiddenEncounters = <(String, String, String)>{};
  final _dismissed = <(String, String)>{};
  List<DiplomacyNoticeView> _pending = const [];
  bool minimized = false;
  DiplomacyNoticeView? get current => _pending.firstOrNull;
  int get count => _pending.length;

  void observe(
    PlayerMapView player, {
    required Object session,
    required bool enabled,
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
    _session = session;
    _recipient = recipient;
    _revision = player.stamp.revision;
    _refresh(enabled ? _incoming(player) : const []);
  }

  void _refresh(List<DiplomacyNoticeView> available) {
    _dismissed.retainAll(available.map((notice) => notice.key));
    final previous = current?.key;
    final hideEncounters = _hiddenEncounters.contains(_recipient);
    _pending = [
      for (final notice in available)
        if (!_dismissed.contains(notice.key) &&
            (!hideEncounters || !notice.isEncounter))
          notice,
    ];
    if (current?.key != previous) minimized = false;
  }

  void dismiss({bool hideEncounters = false}) {
    final notice = current;
    if (notice == null) return;
    _dismissed.add(notice.key);
    if (hideEncounters && notice.isEncounter) {
      _hiddenEncounters.add(_recipient!);
      _pending = _pending.where((item) => !item.isEncounter).toList();
    } else {
      _pending = _pending.skip(1).toList(growable: false);
    }
    minimized = false;
  }
}

List<DiplomacyNoticeView> _incoming(PlayerMapView player) => [
  for (final event in player.recentDiplomacyEvents)
    DiplomaticEventNoticeView(event),
  for (final proposal in player.diplomacy.proposals)
    if (proposal.toPlayerId == player.actorPlayerId)
      DiplomaticProposalNoticeView(proposal),
  for (final message in player.diplomacy.messages)
    if (message.toPlayerId == player.actorPlayerId && message.awaitingResponse)
      DiplomaticMessageNoticeView(message),
];
