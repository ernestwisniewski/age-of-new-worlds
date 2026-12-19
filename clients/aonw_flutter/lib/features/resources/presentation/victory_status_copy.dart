import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../../map/read_model/player_victory_view.dart';

String victoryStatusLabel(
  VictoryStatusView status,
  PlayerVictoryView victory,
  AonwLocalizations l10n, {
  bool compact = false,
}) => switch (status.kind) {
  VictoryStatusKindView.none => compact ? '—' : l10n.resourceText('noVictory'),
  VictoryStatusKindView.conquest => l10n.resourceText(
    compact ? 'goalCompact' : 'conquest',
  ),
  VictoryStatusKindView.culture => l10n.resourceText('culture'),
  VictoryStatusKindView.score =>
    compact
        ? _scoreCompact(victory.remainingTurns, l10n)
        : '${l10n.resourceText('remainingTurns')}: ${victory.remainingTurns}',
  VictoryStatusKindView.domination => _dominationLabel(
    status,
    victory,
    l10n,
    compact,
  ),
};

String _dominationLabel(
  VictoryStatusView status,
  PlayerVictoryView victory,
  AonwLocalizations l10n,
  bool compact,
) {
  final leader = victory.domination
      .where((entry) => entry.playerId == status.leaderPlayerId)
      .firstOrNull;
  if (leader == null || leader.totalPassableHexes == 0) {
    return l10n.resourceText('domination');
  }
  final percent =
      leader.controlledPassableHexes / leader.totalPassableHexes * 100;
  final value = '${percent.toStringAsFixed(0)}%';
  return compact ? value : '${l10n.resourceText('domination')}: $value';
}

String _scoreCompact(int? turns, AonwLocalizations l10n) => switch (turns) {
  null => l10n.resourceText('score'),
  0 => l10n.resourceText('scoreCapCompact'),
  _ => l10n.resourceTurnsCompact(turns),
};

/// The wide HUD shows both the leading share and the threshold. Only use
/// identities present in the recipient's roster.
String victoryPillLabel(
  PlayerMapView player,
  AonwLocalizations l10n, {
  required bool landscape,
  required bool compact,
}) {
  final victory = player.victory;
  final status = victory.status;
  final label = victoryStatusLabel(status, victory, l10n, compact: true);
  if (!landscape || status.kind != VictoryStatusKindView.domination) {
    return label;
  }
  final leader = victory.domination
      .where((entry) => entry.playerId == status.leaderPlayerId)
      .firstOrNull;
  if (leader == null || leader.totalPassableHexes == 0) return label;
  final primary = '${l10n.objectivesMenuBadgeDomination} $label';
  if (compact) return primary;
  final name = player.participants
      .where((p) => p.id == leader.playerId)
      .firstOrNull
      ?.name
      .toUpperCase();
  if (name == null || name.isEmpty) return primary;
  final requiredTurns = victory.dominationRequiredHoldTurns;
  final progress = leader.missingControlHexes == 0
      ? '${leader.holdTurns.clamp(0, requiredTurns)}/${l10n.resourceTurnsCompact(requiredTurns)}'
      : '/ ${victory.dominationRequiredControlPercent.toStringAsFixed(0)}%';
  return '$primary · $name $progress';
}
