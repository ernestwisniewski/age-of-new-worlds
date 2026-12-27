import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../read_model/activity_fact_view.dart';
import '../read_model/activity_history_view.dart';

/// Use only facts disclosed with the event, never the current map's names.
String activityHighlight(AonwLocalizations l10n, ActivityEntryView entry) {
  final title = l10n.activityText(entry.kind.name);
  final name = entry.subjects
      .map((subject) => subject.name)
      .where((value) => value.isNotEmpty)
      .firstOrNull;
  if (name != null) return '$title · $name';
  final fact = entry.facts.whereType<ActivityContentFact>().firstOrNull;
  return fact == null
      ? title
      : '$title · ${_content(l10n, fact.kind, fact.code)}';
}

List<String> activityEntryDetails(
  AonwLocalizations l10n,
  ActivityEntryView entry,
  Map<String, String> playerNames,
) => [
  for (final subject in entry.subjects)
    subject.name.isEmpty ? l10n.commonCities : subject.name,
  for (final fact in entry.facts) _fact(l10n, fact, playerNames),
];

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
