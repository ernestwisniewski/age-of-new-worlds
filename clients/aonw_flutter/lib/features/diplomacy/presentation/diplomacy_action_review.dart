part of 'diplomacy_overlay.dart';

extension _ActionEffect on _ComposerAction {
  String? get effect => switch (this) {
    _ComposerAction.goldGift => 'gift',
    _ComposerAction.friendshipProposal => 'friendship',
    _ComposerAction.truceProposal => 'truce',
    _ComposerAction.message => 'message',
    _ => null,
  };
}

extension _ActionReview on _DiplomacyComposer {
  DiplomaticRelationView? get recipient {
    final id = initialTargetPlayerId;
    if (id == null || id == actorPlayerId) return null;
    return view.relationWith(id);
  }

  // Choose a non-destructive starting point once, without replacing an
  // existing draft when a new projection arrives.
  _ComposerAction get suggestedAction {
    final contact = recipient;
    if (contact == null) return _ComposerAction.message;
    final kind = switch (contact.status) {
      DiplomaticRelationStatusView.war ||
      DiplomaticRelationStatusView.hostile => DiplomaticProposalKindView.truce,
      DiplomaticRelationStatusView.truce ||
      DiplomaticRelationStatusView.neutral =>
        DiplomaticProposalKindView.friendship,
      DiplomaticRelationStatusView.friendly => null,
    };
    if (kind == null || _pendingProposal(contact, kind)) {
      return _ComposerAction.message;
    }
    return kind == DiplomaticProposalKindView.truce
        ? _ComposerAction.truceProposal
        : _ComposerAction.friendshipProposal;
  }

  Object get reviewScope => (
    actorPlayerId,
    initialTargetPlayerId,
    playerNames[initialTargetPlayerId],
    inspectionScope,
    currentTurn,
    recipient?.status,
    recipient?.statusExpiresOnTurn,
  );

  // Only rule out orders contradicted by this player's projection. The
  // engine checks cooldowns, payment availability and the latest revision.
  String? blockedReason(AonwLocalizations l10n, _ComposerAction action) {
    final target = recipient;
    if (target == null) return null;
    final status = target.status;
    return switch (action) {
      _ComposerAction.declareWar => _warBlock(l10n, target),
      _ComposerAction.goldGift => _giftBlock(l10n, status),
      _ComposerAction.friendshipProposal => _proposalBlock(
        l10n,
        target,
        DiplomaticProposalKindView.friendship,
      ),
      _ComposerAction.truceProposal => _proposalBlock(
        l10n,
        target,
        DiplomaticProposalKindView.truce,
      ),
      _ComposerAction.message => null,
      _ComposerAction.resourceTrade || _ComposerAction.resourceExchange =>
        status == DiplomaticRelationStatusView.war
            ? l10n.resourceTradeOfferText('war')
            : null,
    };
  }

  String? _giftBlock(
    AonwLocalizations l10n,
    DiplomaticRelationStatusView status,
  ) => switch (status) {
    DiplomaticRelationStatusView.war || DiplomaticRelationStatusView.truce =>
      l10n.diplomacyFailure('diplomacyGoldGiftBlockedByRelation'),
    _ => null,
  };

  String? _warBlock(AonwLocalizations l10n, DiplomaticRelationView target) {
    if (target.status == DiplomaticRelationStatusView.war) {
      return l10n.diplomacyFailure('diplomacyWarAlreadyActive');
    }
    final expiry = target.statusExpiresOnTurn;
    if (target.status == DiplomaticRelationStatusView.truce &&
        expiry != null &&
        (currentTurn == null || currentTurn! < expiry)) {
      return l10n.diplomacyFailure('diplomacyTruceActive');
    }
    return null;
  }

  String? _proposalBlock(
    AonwLocalizations l10n,
    DiplomaticRelationView target,
    DiplomaticProposalKindView kind,
  ) {
    final status = target.status;
    if (kind == DiplomaticProposalKindView.truce &&
        status != DiplomaticRelationStatusView.war &&
        status != DiplomaticRelationStatusView.hostile) {
      return l10n.diplomacyReview('needConflict');
    }
    if (kind == DiplomaticProposalKindView.friendship &&
        (status == DiplomaticRelationStatusView.war ||
            status == DiplomaticRelationStatusView.friendly)) {
      return l10n.diplomacyReview('needPeace');
    }
    return _pendingProposal(target, kind)
        ? l10n.diplomacyFailure('diplomacyDuplicateProposal')
        : null;
  }

  bool _pendingProposal(
    DiplomaticRelationView target,
    DiplomaticProposalKindView kind,
  ) => view.proposals.any(
    (offer) =>
        offer.kind == kind &&
        (currentTurn == null || currentTurn! < offer.expiresOnTurn) &&
        offer.fromPlayerId == actorPlayerId &&
        offer.toPlayerId == target.counterpartPlayerId,
  );
}

final class _WarConfirmation extends StatelessWidget {
  const _WarConfirmation({
    required this.name,
    required this.cancelFocus,
    required this.onCancel,
    required this.onConfirm,
  });

  final String name;
  final FocusNode cancelFocus;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final heading = l10n.diplomacyConfirmWar(name);
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onCancel},
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AonwSpacing.md),
        decoration: BoxDecoration(
          color: AonwColorTokens.dangerSubtle,
          borderRadius: BorderRadius.circular(AonwRadii.panel),
          border: Border.all(color: AonwColorTokens.danger),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AonwSpacing.sm,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(heading, style: AonwTextStyles.bodyStrong),
            ),
            Text(l10n.diplomacyReview('war'), style: AonwTextStyles.body),
            _actions(context, heading),
          ],
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, String heading) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: AonwSpacing.sm,
      runSpacing: AonwSpacing.sm,
      children: [
        FilledButton(
          key: const ValueKey('confirm-diplomacy-war'),
          style: AonwButtonStyles.action(colors, destructive: true),
          onPressed: onConfirm,
          child: Text(
            DiplomacyCopy.of(context).name(_ComposerAction.declareWar),
            semanticsLabel: heading,
            textAlign: TextAlign.center,
          ),
        ),
        OutlinedButton(
          key: const ValueKey('cancel-diplomacy-war'),
          focusNode: cancelFocus,
          style: AonwButtonStyles.action(colors, outlined: true),
          onPressed: onCancel,
          child: Text(context.aonwL10n.gamepadActionCancel),
        ),
      ],
    );
  }
}
