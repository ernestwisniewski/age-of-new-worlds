import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../read_model/activity_fact_view.dart';
import '../read_model/activity_history_view.dart';

final class ActivityEntryCard extends StatelessWidget {
  const ActivityEntryCard({
    required this.entry,
    required this.playerNames,
    required this.onFocus,
    super.key,
  });
  final ActivityEntryView entry;
  final Map<String, String> playerNames;
  final ValueChanged<MapHexCoordinate> onFocus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final subject = entry.subjects.firstOrNull;
    final coordinate = entry.coordinate ?? subject?.coordinate;
    final details = [
      for (final subject in entry.subjects)
        subject.name.isEmpty ? l10n.commonCities : subject.name,
      for (final fact in entry.facts) _fact(l10n, fact, playerNames),
    ];
    return Card(
      key: ValueKey(('activity-entry', entry.sequence)),
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, coordinate),
            for (final detail in details.take(2)) Text(detail),
            if (details.length > 2)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(l10n.activityText('details')),
                children: [
                  for (final detail in details.skip(2))
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(detail),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, MapHexCoordinate? coordinate) {
    final l10n = context.aonwL10n;
    final subject = entry.subjects.firstOrNull;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subject?.unitKind case final kind?)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AonwSpriteThumbnail(
              frame: SpriteFrameId('unit.${kind.name}.idle.0'),
              size: 40,
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.activityText(entry.kind.name),
                style: AonwTextStyles.cardTitle,
              ),
              Text(l10n.activityTurn(entry.turn)),
            ],
          ),
        ),
        if (coordinate != null)
          IconButton(
            key: ValueKey(('activity-focus', entry.sequence)),
            tooltip: l10n.activityText('focus'),
            onPressed: () => onFocus(coordinate),
            icon: const Icon(Icons.my_location),
          ),
      ],
    );
  }
}

String _fact(
  AonwLocalizations l10n,
  ActivityFactView fact,
  Map<String, String> players,
) => switch (fact) {
  ActivityPlayerFact(:final playerId) =>
    players[playerId] ?? l10n.activityText('unknownPlayer'),
  ActivityDecisionFact(:final accepted) => l10n.activityText(
    accepted ? 'accepted' : 'rejected',
  ),
  ActivityNumberFact(:final metric, :final value) =>
    '${l10n.activityText(metric.name)}: ${NumberFormat.decimalPattern(l10n.localeName).format(value)}',
  ActivityContentFact(:final kind, :final code) => _content(l10n, kind, code),
};

String _content(
  AonwLocalizations l10n,
  ActivityContentKind kind,
  String code,
) => switch (kind) {
  ActivityContentKind.building ||
  ActivityContentKind.wonder => l10n.cityContentName(code),
  ActivityContentKind.technology => l10n.technologyName(code),
  ActivityContentKind.objective => l10n.objectiveType(code),
  ActivityContentKind.stability => l10n.resourceText(code),
  ActivityContentKind.improvement => _improvementName(l10n, code),
  ActivityContentKind.outcome => l10n.turnText(
    'outcome${code[0].toUpperCase()}${code.substring(1)}',
  ),
  _ => _diplomacyContent(l10n, kind, code),
};

String _improvementName(AonwLocalizations l10n, String code) =>
    code == 'road' ? l10n.activityText('road') : l10n.presentationName(code);

String _diplomacyContent(
  AonwLocalizations l10n,
  ActivityContentKind kind,
  String code,
) => switch (kind) {
  ActivityContentKind.proposal => l10n.diplomaticProposalName(code),
  ActivityContentKind.scoreReason => l10n.diplomacyScoreReason(code),
  _ => l10n.presentationName(code),
};
