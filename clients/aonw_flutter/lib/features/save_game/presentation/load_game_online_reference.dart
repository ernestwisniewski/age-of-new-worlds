part of 'load_game_screen.dart';

final class _ImportedOnlineReference extends StatelessWidget {
  const _ImportedOnlineReference({
    required this.entry,
    required this.busy,
    required this.onResume,
    required this.onReplay,
    required this.onExport,
  });

  final MatchHistoryEntryView entry;
  final bool busy;
  final Future<void> Function(String) onResume;
  final Future<void> Function(MatchHistoryEntryView)? onReplay;
  final Future<void> Function(String)? onExport;

  @override
  Widget build(BuildContext context) => Card(
    key: const ValueKey('imported-online-reference'),
    child: Padding(
      padding: const EdgeInsets.all(AonwSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.aonwL10n.matchIdentifier(entry.match.matchId)),
          Text(context.aonwL10n.onlineReferenceHelp),
          _OnlineSaveActions(
            matchId: entry.match.matchId,
            enabled: !busy,
            resuming: false,
            onResume:
                entry.match.phase != MultiplayerMatchPhase.finished &&
                    entry.resignedAt == null &&
                    entry.kickedAt == null
                ? () => onResume(entry.match.matchId)
                : null,
            onReplay: entry.replayAvailable && onReplay != null
                ? () => onReplay!(entry)
                : null,
            onExport: onExport != null
                ? () => onExport!(entry.match.matchId)
                : null,
          ),
        ],
      ),
    ),
  );
}
