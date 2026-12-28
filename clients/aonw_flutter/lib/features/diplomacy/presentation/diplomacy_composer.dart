part of 'diplomacy_overlay.dart';

enum _ComposerAction {
  declareWar,
  goldGift,
  friendshipProposal,
  truceProposal,
  message,
  resourceTrade,
  resourceExchange,
}

final class _DiplomacyComposer extends StatefulWidget {
  const _DiplomacyComposer({
    required this.view,
    required this.actorPlayerId,
    required this.currentTurn,
    required this.inspectionScope,
    required this.enabled,
    required this.onAction,
    required this.initialAction,
    this.playerNames = const {},
    this.initialTargetPlayerId,
    this.initialPurchase,
    this.tradeOffers,
    this.onInspectTradeOffers,
    super.key,
  });

  final DiplomacyView view;
  final String actorPlayerId;
  final int? currentTurn;
  final Object? inspectionScope;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final MapResource? initialPurchase;
  final _ComposerAction? initialAction;
  final ResourceTradeOffersState? tradeOffers;
  final ValueChanged<String>? onInspectTradeOffers;

  @override
  State<_DiplomacyComposer> createState() => _DiplomacyComposerState();
}

final class _DiplomacyComposerState extends State<_DiplomacyComposer>
    with AutomaticKeepAliveClientMixin {
  // Conversation history can scroll the entire form out of the list.
  @override
  bool get wantKeepAlive => true;

  // Switching offers must never copy a gift into a truce payment.
  final _giftAmount = TextEditingController(text: '5');
  final _truceAmount = TextEditingController(text: '0');
  final _cancelFocus = FocusNode(debugLabel: 'Cancel war declaration');
  late var _action = widget.initialAction ?? widget.suggestedAction;
  var _topic = DiplomaticMessageTopicView.avoidEscalation;
  Object? _confirmation;
  var _invalid = false;

  @override
  void didUpdateWidget(covariant _DiplomacyComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || oldWidget.reviewScope != widget.reviewScope) {
      _confirmation = null;
    }
  }

  @override
  void dispose() {
    _giftAmount.dispose();
    _truceAmount.dispose();
    _cancelFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final copy = DiplomacyCopy.of(context);
    final target = widget.recipient?.counterpartPlayerId;
    final blocked = widget.blockedReason(context.aonwL10n, _action);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.md,
      children: [
        DiplomacySectionHeading(copy.compose),
        _actionField(copy),
        if (!_isTrade || blocked == null) ..._fields(copy),
        if (blocked != null)
          Text(
            blocked,
            key: const ValueKey('diplomacy-blocked'),
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.warning,
            ),
          )
        else if (_action.effect case final effect?)
          Text(
            context.aonwL10n.diplomacyReview(effect),
            style: AonwTextStyles.bodySmall,
          ),
        if (_invalid)
          Text(
            copy.invalid,
            key: const ValueKey('diplomacy-form-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (_confirmation case final token?)
          _WarConfirmation(
            name: copy.participant(target!, widget.playerNames),
            cancelFocus: _cancelFocus,
            onCancel: () => _cancelWar(token),
            onConfirm: () => _confirmWar(token),
          )
        else if (!_isTrade)
          _submitButton(copy, target, blocked == null),
      ],
    );
  }

  Widget _actionField(DiplomacyCopy copy) =>
      DropdownButtonFormField<_ComposerAction>(
        key: const ValueKey('diplomacy-action'),
        initialValue: _action,
        isExpanded: true,
        itemHeight: null,
        decoration: aonwDialogField(copy.action),
        items: [
          for (final value in _ComposerAction.values)
            DropdownMenuItem(value: value, child: Text(copy.name(value))),
        ],
        onChanged: widget.enabled
            ? (value) => setState(() {
                _action = value!;
                _confirmation = null;
                _invalid = false;
              })
            : null,
      );

  Widget _submitButton(DiplomacyCopy copy, String? target, bool allowed) {
    final war = _action == _ComposerAction.declareWar;
    final colors = Theme.of(context).colorScheme;
    final label = war ? copy.name(_action) : copy.send;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: FilledButton(
        key: const ValueKey('submit-diplomacy-action'),
        onPressed: widget.enabled && allowed && target != null ? _submit : null,
        style: AonwButtonStyles.action(colors, destructive: war),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AonwSpacing.sm,
          children: [
            if (war) const Icon(Icons.gavel_outlined, size: 16),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                semanticsLabel: target == null
                    ? label
                    : '$label · ${copy.participant(target, widget.playerNames)}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _fields(DiplomacyCopy copy) => switch (_action) {
    _ComposerAction.declareWar => const [],
    _ComposerAction.goldGift => [
      _numberField(copy.amount, _giftAmount, 'diplomacy-amount'),
    ],
    _ComposerAction.truceProposal => [
      _numberField(copy.amount, _truceAmount, 'diplomacy-amount'),
    ],
    _ComposerAction.friendshipProposal => const [],
    _ComposerAction.message => [
      DropdownButtonFormField<DiplomaticMessageTopicView>(
        key: const ValueKey('diplomacy-topic'),
        initialValue: _topic,
        isExpanded: true,
        itemHeight: null,
        decoration: aonwDialogField(copy.topic),
        items: [
          for (final value in DiplomaticMessageTopicView.values)
            DropdownMenuItem(value: value, child: Text(copy.name(value))),
        ],
        onChanged: widget.enabled
            ? (value) => setState(() => _topic = value!)
            : null,
      ),
    ],
    _ComposerAction.resourceTrade || _ComposerAction.resourceExchange => [
      ResourceTradeEditor(
        key: ValueKey((
          widget.initialTargetPlayerId,
          _action,
          widget.initialPurchase,
        )),
        initialPurchase: widget.initialPurchase,
        counterpartPlayerId: widget.recipient?.counterpartPlayerId,
        state: widget.tradeOffers,
        exchange: _action == _ComposerAction.resourceExchange,
        enabled: widget.enabled,
        onAction: widget.onAction,
        onRetry: widget.onInspectTradeOffers,
      ),
    ],
  };

  Widget _numberField(
    String label,
    TextEditingController controller,
    String key,
  ) => TextField(
    key: ValueKey(key),
    controller: controller,
    enabled: widget.enabled,
    onChanged: (_) {
      if (_invalid) setState(() => _invalid = false);
    },
    decoration: aonwDialogField(label),
    keyboardType: TextInputType.number,
  );

  bool get _isTrade =>
      _action == _ComposerAction.resourceTrade ||
      _action == _ComposerAction.resourceExchange;

  void _submit() {
    if (!mounted || !widget.enabled || _confirmation != null) return;
    final target = widget.recipient?.counterpartPlayerId;
    if (target == null ||
        widget.blockedReason(context.aonwL10n, _action) != null) {
      return;
    }
    if (_action == _ComposerAction.declareWar) {
      setState(() => _confirmation = Object());
      // Enter twice must never declare war. Focus attaches on the next build.
      _cancelFocus.requestFocus();
      return;
    }
    final action = _draftAction(target);
    setState(() => _invalid = action == null);
    if (action != null) widget.onAction(action);
  }

  void _cancelWar(Object token) {
    if (!mounted || !identical(token, _confirmation)) return;
    setState(() => _confirmation = null);
  }

  void _confirmWar(Object token) {
    if (!mounted || !identical(token, _confirmation) || !widget.enabled) return;
    final target = widget.recipient?.counterpartPlayerId;
    _cancelWar(token);
    if (_action != _ComposerAction.declareWar ||
        target == null ||
        widget.blockedReason(context.aonwL10n, _action) != null) {
      return;
    }
    widget.onAction(DeclareWarActionView(target));
  }

  DiplomacyActionView? _draftAction(String target) => switch (_action) {
    _ComposerAction.goldGift => _goldGift(target),
    _ComposerAction.friendshipProposal => SendDiplomaticProposalActionView(
      targetPlayerId: target,
      kind: DiplomaticProposalKindView.friendship,
      goldPayment: 0,
    ),
    _ComposerAction.truceProposal => _truceProposal(target),
    _ComposerAction.message => SendDiplomaticMessageActionView(
      targetPlayerId: target,
      topic: _topic,
    ),
    _ComposerAction.declareWar ||
    _ComposerAction.resourceTrade ||
    _ComposerAction.resourceExchange => null,
  };

  DiplomacyActionView? _goldGift(String target) {
    final amount = int.tryParse(_giftAmount.text, radix: 10);
    if (amount == null || amount <= 0) return null;
    return SendGoldGiftActionView(targetPlayerId: target, amount: amount);
  }

  DiplomacyActionView? _truceProposal(String target) {
    final amount = int.tryParse(_truceAmount.text, radix: 10);
    if (amount == null || amount < 0) return null;
    return SendDiplomaticProposalActionView(
      targetPlayerId: target,
      kind: DiplomaticProposalKindView.truce,
      goldPayment: amount,
    );
  }
}
