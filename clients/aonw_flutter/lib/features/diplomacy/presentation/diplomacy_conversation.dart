part of 'diplomacy_overlay.dart';

extension _DiplomacyConversation on _DiplomacyPanelState {
  List<Widget> _proposals(
    DiplomacyCopy copy,
    bool enabled,
    Iterable<DiplomaticProposalView> proposals,
  ) {
    if (_relation == null || proposals.isEmpty) return const [];
    return [
      DiplomacySectionHeading(copy.proposals),
      for (final proposal in proposals)
        DiplomacyProposalCard(
          actorPlayerId: widget.actorPlayerId,
          playerNames: widget.playerNames,
          proposal: proposal,
          currentTurn: widget.currentTurn,
          enabled: enabled,
          onAction: widget.onAction,
        ),
    ];
  }

  Widget _heading(String label) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: DiplomacySectionHeading(label),
  );

  bool _active(int expiry) =>
      widget.currentTurn == null || widget.currentTurn! < expiry;

  bool _incoming(DiplomaticMessageView message) =>
      message.toPlayerId == widget.actorPlayerId &&
      message.awaitingResponse &&
      message.response == null &&
      _active(message.expiresOnTurn);

  Iterable<DiplomaticMessageView> get _messages => widget.view.messages.where(
    (message) => _between(message.fromPlayerId, message.toPlayerId),
  );

  Widget _messageCard(DiplomaticMessageView message, bool enabled) =>
      DiplomacyMessageCard(
        actorPlayerId: widget.actorPlayerId,
        playerNames: widget.playerNames,
        message: message,
        currentTurn: widget.currentTurn,
        enabled: enabled,
        onAction: widget.onAction,
      );

  List<Widget> _pendingReplies(
    DiplomacyCopy copy,
    bool enabled,
    Iterable<DiplomaticProposalView> proposals,
  ) {
    if (_relation == null) return const [];
    final messages = _messages.where(_incoming);
    return [
      ..._proposals(
        copy,
        enabled,
        proposals.where((p) => p.toPlayerId == widget.actorPlayerId),
      ),
      if (messages.isNotEmpty) DiplomacySectionHeading(copy.messages),
      for (final message in messages) _messageCard(message, enabled),
    ];
  }

  List<Widget> _conversation(DiplomacyCopy copy, bool enabled) {
    final past = _messages.where((message) => !_incoming(message));
    final messages = _showRepliesFirst
        ? past
        : _messages.where(_incoming).followedBy(past);
    return [
      if (messages.isNotEmpty) _heading(copy.messages),
      for (final message in messages) _messageCard(message, enabled),
      if (!_showTreatiesFirst) ..._agreements(copy),
    ];
  }

  List<Widget> _agreements(DiplomacyCopy copy) {
    final agreements = widget.view.resourceTradeAgreements.where(
      (deal) =>
          deal.remainingTurns > 0 &&
          _between(deal.exporterPlayerId, deal.importerPlayerId),
    );
    return [
      if (agreements.isNotEmpty) _heading(copy.agreements),
      for (final agreement in agreements)
        _AgreementCard(agreement: agreement, playerNames: widget.playerNames),
    ];
  }

  bool _between(String first, String second) =>
      first == widget.actorPlayerId && second == _target ||
      second == widget.actorPlayerId && first == _target;
}
