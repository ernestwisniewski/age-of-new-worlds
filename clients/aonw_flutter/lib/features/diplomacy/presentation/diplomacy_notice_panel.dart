import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/diplomacy_state.dart';
import '../read_model/diplomacy_event_view.dart';
import '../read_model/diplomacy_notice_view.dart';
import '../read_model/diplomacy_view.dart';
import 'diplomacy_copy.dart';

part 'diplomacy_notice_body.dart';
part 'diplomacy_notice_decision.dart';
part 'diplomacy_notice_footer.dart';
part 'diplomacy_notice_header.dart';

final class DiplomacyNoticePanel extends StatelessWidget {
  const DiplomacyNoticePanel({
    required this.notice,
    required this.currentTurn,
    required this.relation,
    required this.counterpart,
    required this.state,
    required this.onAction,
    required this.onDismiss,
    required this.onMinimize,
    required this.hideEncounters,
    required this.onHideEncounters,
    super.key,
  });

  final DiplomacyNoticeView notice;
  final int currentTurn;
  final DiplomaticRelationView? relation;
  final MatchParticipantView? counterpart;
  final DiplomacyState state;
  final ValueChanged<DiplomacyActionView> onAction;
  final VoidCallback onDismiss;
  final VoidCallback onMinimize;
  final bool hideEncounters;
  final ValueChanged<bool> onHideEncounters;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: notice.isEncounter ? 524 : 544,
            maxHeight: bounds.maxHeight * 0.86,
          ),
          child: Semantics(
            container: true,
            liveRegion: true,
            child: AonwModalSurface(
              child: SingleChildScrollView(child: _content(context)),
            ),
          ),
        ),
      );
    },
  );

  String _caption(BuildContext context, MatchParticipantView? player) {
    final l10n = context.aonwL10n;
    if (player == null) return l10n.undisclosedParticipant;
    if (!notice.isEncounter) return player.name;
    final leader = l10n.diplomacyEncounterLeader(player.country.name);
    return leader.isEmpty ? player.name : '$leader - ${player.name}';
  }

  Widget _content(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final participant = counterpart;
    final country = participant == null
        ? null
        : context.aonwL10n.countryName(participant.country.name);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NoticeHeader(
          notice: notice,
          name: _caption(context, participant),
          country: country,
          accent: participant == null
              ? AonwColorTokens.brand
              : Color(participant.colorValue),
          onMinimize: state.commandPending ? null : onMinimize,
        ),
        if (state.commandPending)
          LinearProgressIndicator(semanticsLabel: copy.pending),
        if (state.failure case final failure?)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Text(
              copy.failure(failure),
              key: const ValueKey('diplomacy-notice-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        _NoticeBody(
          notice: notice,
          country: country,
          currentTurn: currentTurn,
          relation: relation,
        ),
        _NoticeFooter(
          notice: notice,
          enabled: !state.commandPending,
          onAction: onAction,
          onDismiss: onDismiss,
          hideEncounters: hideEncounters,
          onHideEncounters: onHideEncounters,
        ),
      ],
    );
  }
}
