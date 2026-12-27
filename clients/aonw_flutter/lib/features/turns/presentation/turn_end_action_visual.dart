part of 'turn_hud.dart';

final class _EndTurnVisual {
  const _EndTurnVisual({
    required this.surface,
    required this.border,
    required this.glow,
    required this.foreground,
    required this.label,
    required this.tooltip,
    required this.icon,
  });

  final BoxDecoration surface;
  final Color border;
  final Color glow;
  final Color foreground;
  final String label;
  final String tooltip;
  final AonwToolbarIconData icon;

  List<BoxShadow> get shadows => [
    const BoxShadow(
      color: Color(0x73000000),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
    BoxShadow(color: glow.withAlpha(96), blurRadius: 20),
  ];

  factory _EndTurnVisual.resolve(
    BuildContext context,
    _EndTurnAction action,
    _EndTurnMode mode,
  ) {
    final l10n = context.aonwL10n;
    final framed = AonwHudFrame.reservesMenu(context);
    final card = MapBottomDockLayout.of(context)?.card == true;
    return switch (mode) {
      _EndTurnMode.waiting => _EndTurnVisual(
        surface: const BoxDecoration(color: AonwMapStyle.surface),
        border: AonwMapStyle.line,
        glow: AonwMapStyle.line,
        foreground: AonwMapStyle.muted,
        label: l10n.waitingTurnButtonLabel.toUpperCase(),
        tooltip: _waitingTooltip(l10n, action),
        icon: AonwToolbarIconData.hourglass,
      ),
      _EndTurnMode.ready => _EndTurnVisual(
        surface: _readySurface(card: card, framed: framed),
        border: card ? AonwMapStyle.line : AonwColorTokens.copperDeep,
        glow: AonwColorTokens.copper,
        foreground: card ? AonwMapStyle.gold : AonwColorTokens.background,
        label: action.turnMode == MatchTurnModeView.simultaneous
            ? l10n.submitTurn.toUpperCase()
            : l10n.endTurnButtonLabel.toUpperCase(),
        tooltip: _readyTooltip(l10n, action),
        icon: AonwToolbarIconData.checkCircle,
      ),
      _EndTurnMode.action => _EndTurnVisual(
        surface: _actionSurface(framed: framed),
        border: AonwColorTokens.brandLight.withAlpha(210),
        glow: AonwColorTokens.brandLight,
        foreground: AonwColorTokens.brandLight,
        label: _actionLabel(l10n, action),
        tooltip: _actionTooltip(l10n, action),
        icon: switch (action.nextTarget) {
          PendingUnitTurnActionView(withdrawalDue: != null) =>
            AonwToolbarIconData.warning,
          _ => AonwToolbarIconData.arrowRight,
        },
      ),
    };
  }

  static BoxDecoration _readySurface({
    required bool card,
    required bool framed,
  }) {
    if (card) return const BoxDecoration(color: AonwMapStyle.subtle);
    if (framed) return const BoxDecoration(color: AonwMapStyle.gold);
    return const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AonwColorTokens.brand, Color(0xFFB68838)],
      ),
    );
  }

  static BoxDecoration _actionSurface({required bool framed}) {
    if (framed) return const BoxDecoration(color: AonwMapStyle.surface);
    final base = AonwColorTokens.surface.withAlpha(222);
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(base, Colors.white, 0.08)!, base],
      ),
    );
  }
}

String _waitingTooltip(AonwLocalizations l10n, _EndTurnAction action) {
  if (action.turn.outcome.isTerminal) return _turnStatus(l10n, action.turn);
  return _withSubmissionProgress(
    l10n,
    action.turn,
    _waitingStatus(l10n, action),
  );
}

String _waitingStatus(AonwLocalizations l10n, _EndTurnAction action) {
  if (action.workLoading) return l10n.turnWorkLoadingTooltip;
  if (action.action.inFlight || action.aiTurn.inFlight) {
    return l10n.turnText(
      action.turnMode == MatchTurnModeView.simultaneous
          ? 'actionSubmitting'
          : 'actionEnding',
    );
  }
  if (action.turnMode != MatchTurnModeView.simultaneous ||
      !action.turn.ownSubmitted) {
    return _turnStatus(l10n, action.turn);
  }
  final turn = action.turn;
  return turn.requiredSubmissionCount > 0 &&
          turn.submittedCount >= turn.requiredSubmissionCount
      ? l10n.bottomToolbarResolvingTurn
      : l10n.waitingForPlayersTooltip;
}

String _readyTooltip(AonwLocalizations l10n, _EndTurnAction action) =>
    _withSubmissionProgress(
      l10n,
      action.turn,
      action.turnMode == MatchTurnModeView.simultaneous
          ? l10n.submitTurnTooltip(action.turn.number)
          : l10n.endTurnTooltip(action.turn.number),
    );

String _actionLabel(AonwLocalizations l10n, _EndTurnAction action) =>
    switch (action.nextTarget) {
      PendingUnitTurnActionView() =>
        action.currentActionIndex < 0 || action.pendingWork?.actions.length == 1
            ? l10n.turnSelectUnit
            : l10n.turnNextUnit,
      PendingCityProductionTurnActionView() => l10n.turnChooseProduction,
      PendingResearchTurnActionView() => l10n.turnActionResearchLabel,
      null => l10n.turnActionButtonLabel.toUpperCase(),
    };

String _actionTooltip(AonwLocalizations l10n, _EndTurnAction action) {
  if (action.hasPrimaryManualDecision) {
    return action.primaryManualDecisionTooltip ??
        l10n.turnText('statusPendingAction');
  }
  final options = action.pendingWork?.actions ?? const [];
  final navigation = options.isEmpty
      ? l10n.nextActionTooltip
      : l10n.nextActionWithCountTooltip(options.length);
  final next = action.nextTarget;
  if (next == null) return navigation;
  final label = _TurnActionCopy.label(l10n, next, action.recipient);
  final kind = _TurnActionCopy.kind(l10n, next);
  return '$label · $kind\n$navigation';
}

String _withSubmissionProgress(
  AonwLocalizations l10n,
  RecipientTurnView turn,
  String tooltip,
) => turn.requiredSubmissionCount <= 1
    ? tooltip
    : '$tooltip\n${l10n.turnSummary('progress', turn.number, turn.submittedCount, turn.requiredSubmissionCount)}';
