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
    required this.relations,
    required this.enabled,
    required this.onAction,
    required this.initialAction,
    this.playerNames = const {},
    this.initialTargetPlayerId,
    this.tradeOffers,
    this.onInspectTradeOffers,
    super.key,
  });

  final List<DiplomaticRelationView> relations;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final _ComposerAction initialAction;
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

  late final _amount = TextEditingController(
    text: widget.initialAction == _ComposerAction.truceProposal ? '0' : '1',
  );
  late var _action = widget.initialAction;
  var _topic = DiplomaticMessageTopicView.avoidEscalation;
  late final String? _target = widget.initialTargetPlayerId;
  var _invalid = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final copy = DiplomacyCopy.of(context);
    final target = _resolvedTarget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.md,
      children: [
        DiplomacySectionHeading(copy.compose),
        DropdownButtonFormField<_ComposerAction>(
          key: const ValueKey('diplomacy-action'),
          initialValue: _action,
          isExpanded: true,
          itemHeight: null,
          decoration: _diplomacyField(copy.action),
          items: [
            for (final value in _ComposerAction.values)
              DropdownMenuItem(value: value, child: Text(copy.name(value))),
          ],
          onChanged: widget.enabled
              ? (value) => setState(() {
                  _action = value!;
                  _invalid = false;
                })
              : null,
        ),
        ..._fields(copy),
        if (_invalid)
          Text(
            copy.invalid,
            key: const ValueKey('diplomacy-form-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (!_isTrade) _submitButton(copy, target),
      ],
    );
  }

  Widget _submitButton(DiplomacyCopy copy, String? target) {
    final war = _action == _ComposerAction.declareWar;
    final colors = Theme.of(context).colorScheme;
    final label = war ? copy.name(_action) : copy.send;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: FilledButton(
        key: const ValueKey('submit-diplomacy-action'),
        onPressed: widget.enabled && target != null ? _submit : null,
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
    _ComposerAction.goldGift || _ComposerAction.truceProposal => [
      _numberField(copy.amount, _amount, 'diplomacy-amount'),
    ],
    _ComposerAction.friendshipProposal => const [],
    _ComposerAction.message => [
      DropdownButtonFormField<DiplomaticMessageTopicView>(
        key: const ValueKey('diplomacy-topic'),
        initialValue: _topic,
        isExpanded: true,
        itemHeight: null,
        decoration: _diplomacyField(copy.topic),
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
        key: ValueKey((_target, _action)),
        counterpartPlayerId: _resolvedTarget,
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
    decoration: _diplomacyField(label),
    keyboardType: TextInputType.number,
  );

  bool get _isTrade =>
      _action == _ComposerAction.resourceTrade ||
      _action == _ComposerAction.resourceExchange;

  String? get _resolvedTarget {
    final targets = widget.relations.map((value) => value.counterpartPlayerId);
    return _target == null
        ? targets.firstOrNull
        : targets.contains(_target)
        ? _target
        : null;
  }

  void _submit() {
    if (!mounted || !widget.enabled) return;
    final target = _resolvedTarget;
    final action = target == null ? null : _draftAction(target);
    setState(() => _invalid = action == null);
    if (action != null) widget.onAction(action);
  }

  DiplomacyActionView? _draftAction(String target) => switch (_action) {
    _ComposerAction.declareWar => DeclareWarActionView(target),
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
    _ComposerAction.resourceTrade || _ComposerAction.resourceExchange => null,
  };

  DiplomacyActionView? _goldGift(String target) {
    final amount = int.tryParse(_amount.text);
    if (amount == null || amount <= 0) return null;
    return SendGoldGiftActionView(targetPlayerId: target, amount: amount);
  }

  DiplomacyActionView? _truceProposal(String target) {
    final amount = int.tryParse(_amount.text);
    if (amount == null || amount < 0) return null;
    return SendDiplomaticProposalActionView(
      targetPlayerId: target,
      kind: DiplomaticProposalKindView.truce,
      goldPayment: amount,
    );
  }
}
