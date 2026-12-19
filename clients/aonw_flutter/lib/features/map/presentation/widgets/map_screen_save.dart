part of 'map_screen.dart';

final class _SaveAction extends StatelessWidget {
  const _SaveAction({
    required this.localSave,
    required this.localAiTurn,
    required this.localHandoff,
    required this.onSave,
    required this.labeled,
  });

  final LocalSaveState localSave;
  final LocalAiTurnState localAiTurn;
  final LocalHandoffState localHandoff;
  final VoidCallback onSave;
  final bool labeled;

  @override
  Widget build(BuildContext context) {
    final failure = localSave.failure;
    return Column(
      crossAxisAlignment: labeled
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: [
        _button(context),
        if (localSave.phase == LocalSavePhase.saved)
          _SaveMessage(message: context.aonwL10n.gameSaved),
        if (failure != null)
          _SaveMessage(
            message: context.aonwL10n.saveFailure(failure.name),
            error: true,
          ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    final label = localSave.inFlight
        ? context.aonwL10n.savingGame
        : context.aonwL10n.saveGame;
    final blocked =
        localSave.inFlight ||
        localAiTurn.blocksGameplay ||
        localHandoff.blocksGameplay;
    final icon = Icon(
      localSave.inFlight ? Icons.hourglass_top : Icons.save_outlined,
    );
    if (!labeled) {
      return AonwHudIconButton(
        key: const ValueKey('save-game'),
        tooltip: label,
        onPressed: blocked ? null : onSave,
        icon: icon,
      );
    }
    return OutlinedButton.icon(
      key: const ValueKey('save-game'),
      onPressed: blocked ? null : onSave,
      icon: icon,
      label: Text(label),
    );
  }
}

final class _SaveMessage extends StatelessWidget {
  const _SaveMessage({required this.message, this.error = false});

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: AonwPanel(
      padding: const EdgeInsets.all(AonwSpacing.xs),
      child: Text(
        message,
        key: const ValueKey('save-status'),
        style: error
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
    ),
  );
}
