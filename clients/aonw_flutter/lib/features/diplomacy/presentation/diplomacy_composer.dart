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
    super.key,
  });

  final List<DiplomaticRelationView> relations;
  final bool enabled;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final bool initialTrade;

  @override
  State<_DiplomacyComposer> createState() => _DiplomacyComposerState();
}

final class _DiplomacyComposerState extends State<_DiplomacyComposer> {
  final _amount = TextEditingController(text: '1');
  final _duration = TextEditingController(text: '5');
  late var _action = widget.initialTrade
      ? _ComposerAction.resourceTrade
      : _ComposerAction.declareWar;
  var _topic = DiplomaticMessageTopicView.avoidEscalation;
  var _resource = MapResource.iron;
  var _requestedResource = MapResource.marble;
  late String? _target = widget.initialTargetPlayerId;
  var _invalid = false;

  @override
  void dispose() {
    _amount.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final targets = widget.relations
        .map((relation) => relation.counterpartPlayerId)
        .toList(growable: false);
    final target = _resolvedTarget;
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(copy.compose, style: Theme.of(context).textTheme.titleMedium),
            DropdownButtonFormField<String>(
              key: const ValueKey('diplomacy-target'),
              initialValue: target,
              isExpanded: true,
              decoration: InputDecoration(labelText: copy.target),
              items: [
                for (final value in targets)
                  DropdownMenuItem(
                    value: value,
                    child: Text(copy.participant(value, widget.playerNames)),
                  ),
              ],
              onChanged: widget.enabled
                  ? (value) => setState(() => _target = value)
                  : null,
            ),
            DropdownButtonFormField<_ComposerAction>(
              key: const ValueKey('diplomacy-action'),
              initialValue: _action,
              isExpanded: true,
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
    _ComposerAction.resourceTrade => [
      _resourceField(
        copy,
        copy.resource,
        _resource,
        (value) => _resource = value,
      ),
      _numberField(copy.goldPerTurn, _amount, 'diplomacy-amount'),
      _numberField(copy.duration, _duration, 'diplomacy-duration'),
    ],
    _ComposerAction.resourceExchange => [
      _resourceField(
        copy,
        copy.offered,
        _resource,
        (value) => _resource = value,
      ),
      _resourceField(
        copy,
        copy.requested,
        _requestedResource,
        (value) => _requestedResource = value,
      ),
      _numberField(copy.duration, _duration, 'diplomacy-duration'),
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

  Widget _resourceField(
    DiplomacyCopy copy,
    String label,
    MapResource value,
    ValueChanged<MapResource> update,
  ) => DropdownButtonFormField<MapResource>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final resource in MapResource.values)
        DropdownMenuItem(value: resource, child: Text(copy.name(resource))),
    ],
    onChanged: widget.enabled ? (next) => setState(() => update(next!)) : null,
  );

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
    _ComposerAction.resourceTrade => _resourceTrade(target),
    _ComposerAction.resourceExchange => _resourceExchange(target),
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

  DiplomacyActionView? _resourceTrade(String target) {
    final amount = int.tryParse(_amount.text);
    final duration = int.tryParse(_duration.text);
    if (amount == null || amount < 0 || duration == null || duration <= 0) {
      return null;
    }
    return OpenResourceTradeActionView(
      targetPlayerId: target,
      resource: _resource,
      goldPerTurn: amount,
      durationTurns: duration,
    );
  }

  DiplomacyActionView? _resourceExchange(String target) {
    final duration = int.tryParse(_duration.text);
    if (_resource == _requestedResource || duration == null || duration <= 0) {
      return null;
    }
    return OpenResourceExchangeActionView(
      targetPlayerId: target,
      offeredResource: _resource,
      requestedResource: _requestedResource,
      durationTurns: duration,
    );
  }
}
