import 'package:flutter/material.dart';
import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/diplomacy_history_state.dart';
import '../read_model/diplomacy_history_view.dart';
import 'diplomacy_copy.dart';
import 'diplomacy_history_chart.dart';

final class DiplomacyHistorySection extends StatelessWidget {
  const DiplomacyHistorySection({
    required this.state,
    required this.counterpartPlayerId,
    required this.onLoad,
    super.key,
  });
  final DiplomacyHistoryState? state;
  final String counterpartPlayerId;
  final void Function({bool earlier}) onLoad;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final current = state?.counterpartPlayerId == counterpartPlayerId
        ? state
        : null;
    final view = current?.view;
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AonwSpacing.sm,
          children: [
            Text(
              l10n.diplomacyHistoryText('title'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (current == null || current.loading)
              LinearProgressIndicator(
                semanticsLabel: l10n.diplomacyHistoryText('loading'),
              ),
            if (current?.failure case final failure?) ...[
              Text(
                DiplomacyCopy.of(context).failure(failure),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(
                key: const ValueKey('retry-diplomacy-history'),
                onPressed: () => onLoad(earlier: view != null),
                child: Text(l10n.diplomacyHistoryText('retry')),
              ),
            ],
            if (view != null) ..._content(context, view, current!.loading),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    DiplomacyHistoryView view,
    bool loading,
  ) {
    final l10n = context.aonwL10n;
    return [
      if (view.points.isEmpty)
        Text(l10n.diplomacyHistoryText('empty'))
      else
        DiplomacyHistoryChart(view: view),
      if (view.earlierCursor != null)
        TextButton.icon(
          key: const ValueKey('earlier-diplomacy-history'),
          onPressed: loading ? null : () => onLoad(earlier: true),
          icon: const Icon(Icons.history),
          label: Text(l10n.diplomacyHistoryText('earlier')),
        ),
      if (view.points.isNotEmpty)
        ExpansionTile(
          key: ValueKey(('diplomacy-history-entries', counterpartPlayerId)),
          title: Text(l10n.diplomacyHistoryText('changes')),
          children: [
            for (final point in view.points)
              ListTile(
                title: Text(l10n.diplomacyScoreReason(point.reason.name)),
                subtitle: Text(
                  l10n.diplomacyHistoryEntry(
                    point.turn,
                    point.delta,
                    point.scoreAfter,
                  ),
                ),
              ),
          ],
        ),
    ];
  }
}
