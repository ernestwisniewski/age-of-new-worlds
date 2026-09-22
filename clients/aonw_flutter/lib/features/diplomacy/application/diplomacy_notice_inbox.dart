import '../../map/read_model/player_map_view.dart';
import '../read_model/diplomacy_notice_view.dart';

/// Local presentation acknowledgements. Rust supplies pending proposals and
/// message response availability, including expiry at the canonical turn.
final class DiplomacyNoticeInbox {
  Object? _session;
  (String, String, String)? _recipient;
  int? _revision;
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
    if (!identical(_session, session) ||
        _recipient != recipient ||
        _revision != null && player.stamp.revision < _revision!) {
      _dismissed.clear();
      _pending = const [];
      minimized = false;
    }
    _session = session;
    _recipient = recipient;
    _revision = player.stamp.revision;
    final available = enabled
        ? _incoming(player)
        : const <DiplomacyNoticeView>[];
    _dismissed.retainAll(available.map((notice) => notice.key));
    final previous = current?.key;
    _pending = [
      for (final notice in available)
        if (!_dismissed.contains(notice.key)) notice,
    ];
    if (current?.key != previous) minimized = false;
  }

  void dismiss() {
    final notice = current;
    if (notice == null) return;
    _dismissed.add(notice.key);
    _pending = _pending.skip(1).toList(growable: false);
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
