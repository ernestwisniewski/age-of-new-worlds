import 'package:flutter/material.dart';
import '../../../design_system/widgets/aonw_panel.dart';
import '../../../l10n/l10n.dart';
import '../application/diplomacy_state.dart';
import '../read_model/diplomacy_notice_view.dart';
import '../read_model/diplomacy_view.dart';
import 'diplomacy_copy.dart';
import 'diplomacy_event_card.dart';
import 'diplomacy_overlay.dart';

final class DiplomacyNoticePanel extends StatelessWidget {
  const DiplomacyNoticePanel({
    required this.notice,
    required this.actorPlayerId,
    required this.names,
    required this.state,
    required this.onAction,
    required this.onDismiss,
    required this.onMinimize,
    super.key,
  });
  final DiplomacyNoticeView notice;
  final String actorPlayerId;
  final Map<String, String> names;
  final DiplomacyState state;
  final ValueChanged<DiplomacyActionView> onAction;
  final VoidCallback onDismiss;
  final VoidCallback onMinimize;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    return AonwPanel(
      maxWidth: 560,
      semanticLabel: _title(l10n),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _title(l10n),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  key: const ValueKey('minimize-diplomacy-notice'),
                  tooltip: l10n.diplomacyNoticeText('minimize'),
                  onPressed: state.commandPending ? null : onMinimize,
                  icon: const Icon(Icons.minimize),
                ),
              ],
            ),
            if (state.commandPending)
              LinearProgressIndicator(semanticsLabel: copy.pending),
            if (state.failure case final failure?)
              Text(
                copy.failure(failure),
                key: const ValueKey('diplomacy-notice-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            _requestCard(),
            TextButton(
              key: const ValueKey('dismiss-diplomacy-notice'),
              onPressed: state.commandPending ? null : onDismiss,
              child: Text(
                notice is DiplomaticEventNoticeView
                    ? l10n.diplomacyEventText('close')
                    : l10n.diplomacyNoticeText('later'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _title(AonwLocalizations l10n) => notice is DiplomaticEventNoticeView
      ? l10n.diplomacyEventText('title')
      : l10n.diplomacyNoticeText('title');

  Widget _requestCard() => switch (notice) {
    DiplomaticEventNoticeView(:final event) => DiplomacyEventCard(
      event: event,
      names: names,
    ),
    DiplomaticProposalNoticeView(:final proposal) => DiplomacyProposalCard(
      actorPlayerId: actorPlayerId,
      playerNames: names,
      proposal: proposal,
      enabled: !state.commandPending,
      onAction: onAction,
    ),
    DiplomaticMessageNoticeView(:final message) => DiplomacyMessageCard(
      actorPlayerId: actorPlayerId,
      playerNames: names,
      message: message,
      enabled: !state.commandPending,
      onAction: onAction,
    ),
  };
}
