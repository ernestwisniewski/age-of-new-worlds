part of 'turn_hud.dart';

final class _TurnCommandDeck extends StatelessWidget {
  const _TurnCommandDeck({
    required this.turn,
    required this.turnMode,
    required this.action,
    required this.onPrimaryAction,
    required this.localAiTurn,
    this.onNavigateTurn,
    this.selection,
  });

  final RecipientTurnView turn;
  final MatchTurnModeView turnMode;
  final TurnActionState action;
  final Future<void> Function() onPrimaryAction;
  final ValueChanged<int>? onNavigateTurn;
  final LocalAiTurnState localAiTurn;
  final Widget? selection;

  @override
  Widget build(BuildContext context) {
    final failure = _turnFailure(context.aonwL10n, action.failure);
    final aiFailure = localAiTurn.failure == null
        ? null
        : context.aonwL10n.aiTurnFailure(localAiTurn.failure!.name);
    return Stack(
      children: [
        MapBottomDock(
          selection: selection,
          command: FirstTurnGuideTarget(
            key: const ValueKey('turn-hud'),
            anchor: FirstTurnGuideAnchor.turn,
            child: _command(context),
          ),
        ),
        if (failure != null || aiFailure != null)
          Align(
            alignment: const Alignment(0, 0.78),
            child: AonwHudSurface(
              elevation: AonwHudElevation.flat,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: _TurnFailure(message: failure ?? aiFailure!),
            ),
          ),
      ],
    );
  }

  bool get _canNavigate =>
      !action.inFlight &&
      !localAiTurn.blocksGameplay &&
      !turn.outcome.isTerminal &&
      !turn.ownSubmitted &&
      turn.ownState == RecipientTurnStateView.active;

  Widget _command(BuildContext context) => FocusTraversalGroup(
    policy: OrderedTraversalPolicy(),
    child: MapGamepadRegion(
      section: MapHudSection.selectionActions,
      bottomCommand: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AonwSpacing.xs,
        runSpacing: AonwSpacing.xs,
        children: [
          _EndTurnAction(
            turn: turn,
            turnMode: turnMode,
            action: action,
            aiTurn: localAiTurn,
            onPressed: onPrimaryAction,
          ),
          if (turn.requiredSubmissionCount > 1 || onNavigateTurn != null)
            _secondaryActions(context),
        ],
      ),
    ),
  );

  Widget _secondaryActions(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (turn.requiredSubmissionCount > 1) ...[
        Flexible(child: _progress(context)),
        const SizedBox(width: AonwSpacing.xs),
      ],
      if (onNavigateTurn case final navigate?)
        _TurnNavigationActions(enabled: _canNavigate, onNavigate: navigate),
    ],
  );

  Widget _progress(BuildContext context) => Tooltip(
    message: context.aonwL10n.turnSummary(
      'progress',
      turn.number,
      turn.submittedCount,
      turn.requiredSubmissionCount,
    ),
    child: Text(
      '${turn.submittedCount}/${turn.requiredSubmissionCount}',
      key: const ValueKey('turn-progress'),
      style: AonwTextStyles.bodySmall,
    ),
  );
}
