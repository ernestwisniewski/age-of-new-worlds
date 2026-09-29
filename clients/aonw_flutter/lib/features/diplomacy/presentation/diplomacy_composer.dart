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
    this.playerNames = const {},
    this.initialTargetPlayerId,
    this.initialTrade = false,
    this.tradeOffers,
    this.onInspectTradeOffers,
    super.key,
  });

  final List<DiplomaticRelationView> relations;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final bool initialTrade;
  final ResourceTradeOffersState? tradeOffers;
  final ValueChanged<String>? onInspectTradeOffers;

  @override
  State<_DiplomacyComposer> createState() => _DiplomacyComposerState();
}

final class _DiplomacyComposerState extends State<_DiplomacyComposer> {
  final _amount = TextEditingController(text: '1');
  late var _action = widget.initialTrade
      ? _ComposerAction.resourceTrade
      : _ComposerAction.declareWar;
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
    final copy = DiplomacyCopy.of(context);
    final target = _resolvedTarget;
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.md,
          children: [
            Text(copy.compose, style: Theme.of(context).textTheme.titleMedium),
            DropdownButtonFormField<_ComposerAction>(
              key: const ValueKey('diplomacy-action'),
              initialValue: _action,
              isExpanded: true,
              itemHeight: null,
              decoration: InputDecoration(labelText: copy.action),
              items: [
                for (final value in _ComposerAction.values)
                  DropdownMenuItem(value: value, child: Text(copy.name(value))),
              ],
              onChanged: widget.enabled
                  ? (value) => setState(() => _action = value!)
                  : null,
            ),
            ..._fields(copy),
            if (_invalid)
              Text(
                copy.invalid,
                key: const ValueKey('diplomacy-form-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (!_isTrade)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  key: const ValueKey('submit-diplomacy-action'),
                  onPressed: widget.enabled && target != null ? _submit : null,
                  child: Text(copy.send),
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
        decoration: InputDecoration(labelText: copy.topic),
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
    decoration: InputDecoration(labelText: label),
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
