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
    this.pendingWork,
    this.recipient,
    this.currentActionIndex = -1,
    this.workLoading = false,
    this.hasPrimaryManualDecision = false,
    this.primaryManualDecisionTooltip,
    this.onSelectTurnAction,
    this.commandActionKey,
  });

  final RecipientTurnView turn;
  final MatchTurnModeView turnMode;
  final TurnActionState action;
  final Future<void> Function() onPrimaryAction;
  final ValueChanged<int>? onNavigateTurn;
  final LocalAiTurnState localAiTurn;
  final Widget? selection;
  final PendingTurnActionsView? pendingWork;
  final PlayerMapView? recipient;
  final int currentActionIndex;
  final bool workLoading;
  final bool hasPrimaryManualDecision;
  final String? primaryManualDecisionTooltip;
  final ValueChanged<PendingTurnActionView>? onSelectTurnAction;
  final Key? commandActionKey;

  @override
  Widget build(BuildContext context) {
    final failure = _turnFailure(
      context.aonwL10n,
      action.failure ?? action.pendingWork.failure,
    );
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

  Widget _command(BuildContext context) => FocusTraversalGroup(
    policy: OrderedTraversalPolicy(),
    child: MapGamepadRegion(
      section: MapHudSection.selectionActions,
      bottomCommand: true,
      child: _EndTurnAction(
        key: commandActionKey,
        turn: turn,
        turnMode: turnMode,
        action: action,
        aiTurn: localAiTurn,
        onPressed: onPrimaryAction,
        pendingWork: pendingWork,
        recipient: recipient,
        currentActionIndex: currentActionIndex,
        workLoading: workLoading,
        hasPrimaryManualDecision: hasPrimaryManualDecision,
        primaryManualDecisionTooltip: primaryManualDecisionTooltip,
        onSelectTurnAction: onSelectTurnAction,
      ),
    ),
  );
}
