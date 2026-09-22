import 'package:flutter/material.dart';
import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../read_model/diplomacy_event_view.dart';
import 'diplomacy_copy.dart';

final class DiplomacyEventCard extends StatelessWidget {
  const DiplomacyEventCard({
    required this.event,
    required this.names,
    super.key,
  });
  final DiplomacyEventView event;
  final Map<String, String> names;

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final l10n = context.aonwL10n;
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              copy.participant(event.identity.counterpartPlayerId, names),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(l10n.diplomacyObservedTurn(event.identity.observedTurn)),
            const SizedBox(height: AonwSpacing.sm),
            for (final detail in _details(copy, l10n)) Text(detail),
          ],
        ),
      ),
    );
  }

  List<String> _details(DiplomacyCopy copy, AonwLocalizations l10n) =>
      switch (event) {
        DiplomaticContactMetView() => [l10n.diplomacyEventText('contact')],
        DiplomaticProposalAnsweredView(:final kind, :final accepted) => [
          copy.name(kind),
          l10n.diplomacyEventText(accepted ? 'accepted' : 'rejected'),
        ],
        DiplomaticProposalExpiredView(:final kind) => [
          copy.name(kind),
          l10n.diplomacyEventText('expired'),
        ],
        DiplomaticMessageAnsweredView(
          :final topic,
          :final response,
          :final delta,
          :final scoreAfter,
          :final promiseDueTurn,
        ) =>
          [
            copy.name(topic),
            copy.name(response),
            copy.scoreChange(delta),
            copy.score(scoreAfter),
            if (promiseDueTurn != null)
              l10n.diplomacyPromiseDue(promiseDueTurn),
          ],
        DiplomaticPromiseBrokenView(:final delta, :final scoreAfter) => [
          l10n.diplomacyEventText('promiseBroken'),
          copy.scoreChange(delta),
          copy.score(scoreAfter),
        ],
        DiplomaticRelationChangedView(
          :final oldStatus,
          :final newStatus,
          :final reason,
          :final expiresOnTurn,
        ) =>
          [
            '${copy.name(oldStatus)} → ${copy.name(newStatus)}',
            copy.name(reason),
            if (expiresOnTurn != null) copy.expires(expiresOnTurn),
          ],
      };
}
