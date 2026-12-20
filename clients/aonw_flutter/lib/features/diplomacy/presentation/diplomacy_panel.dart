part of 'diplomacy_overlay.dart';

final class DiplomacyPanel extends StatefulWidget {
  const DiplomacyPanel({
    required this.actorPlayerId,
    required this.view,
    required this.state,
    required this.onAction,
    this.onClose,
    this.playerNames = const {},
    this.initialTargetPlayerId,
    this.initialTrade = false,
    this.readOnly = false,
    this.inspectionScope,
    this.onInspectHistory,
    this.onInspectTradeOffers,
    super.key,
  });
  final VoidCallback? onClose;
  final String actorPlayerId;
  final DiplomacyView view;
  final DiplomacyState state;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final bool initialTrade;
  final bool readOnly;
  final ValueChanged<String>? onInspectTradeOffers;
  final Object? inspectionScope;
  final void Function(String counterpart, {bool earlier})? onInspectHistory;

  @override
  State<DiplomacyPanel> createState() => _DiplomacyPanelState();
}

final class _DiplomacyPanelState extends State<DiplomacyPanel> {
  late String? _target =
      widget.initialTargetPlayerId ??
      widget.view.relations.firstOrNull?.counterpartPlayerId;
  var _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadContactQueries();
  }

  @override
  void didUpdateWidget(covariant DiplomacyPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.actorPlayerId != widget.actorPlayerId ||
        oldWidget.initialTargetPlayerId != widget.initialTargetPlayerId) {
      _target =
          widget.initialTargetPlayerId ??
          widget.view.relations.firstOrNull?.counterpartPlayerId;
      _loadContactQueries();
    } else if (oldWidget.inspectionScope != widget.inspectionScope ||
        oldWidget.view.relationWith(_target ?? '') == null &&
            _relation != null) {
      _loadContactQueries();
    }
  }

  DiplomaticRelationView? get _relation =>
      widget.view.relationWith(_target ?? '');

  void _loadContactQueries() {
    final generation = ++_loadGeneration;
    final target = _relation?.counterpartPlayerId;
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          generation == _loadGeneration &&
          _relation?.counterpartPlayerId == target) {
        widget.onInspectHistory?.call(target);
        widget.onInspectTradeOffers?.call(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final enabled = !widget.readOnly && !widget.state.commandPending;
    final relation = _relation;
    final content = ListView(
      key: const ValueKey('diplomacy-content'),
      padding: const EdgeInsets.all(AonwSpacing.lg),
      children: [
        KeyedSubtree(
          key: const ValueKey('diplomacy-target'),
          child: _contactSelector(copy),
        ),
        const SizedBox(height: 14),
        _overview(copy, relation, enabled),
        if (relation != null) ..._conversation(copy, enabled),
      ],
    );
    final onClose = widget.onClose;
    if (onClose == null) return content;
    return Column(
      children: [
        _DiplomacyHeader(
          onClose: onClose,
          subtitle: relation == null
              ? null
              : '${copy.participant(relation.counterpartPlayerId, widget.playerNames)} · ${copy.name(relation.status)}',
        ),
        const AonwGoldDivider(),
        Expanded(child: content),
      ],
    );
  }

  Widget _overview(
    DiplomacyCopy copy,
    DiplomaticRelationView? relation,
    bool enabled,
  ) => LayoutBuilder(
    builder: (context, bounds) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final wide = bounds.maxWidth >= 680 * scale.clamp(1, 2);
      final width = wide ? (bounds.maxWidth - 14) / 2 : bounds.maxWidth;
      // Keep the draft and contact queries mounted across orientation changes.
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          SizedBox(
            width: width,
            child: relation == null
                ? Text(copy.noContacts)
                : _relationship(relation),
          ),
          SizedBox(
            width: width,
            child: _actions(copy, enabled && relation != null),
          ),
        ],
      );
    },
  );

  Widget _relationship(DiplomaticRelationView relation) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      _RelationCard(relation: relation),
      if (widget.onInspectHistory != null)
        DiplomacyHistorySection(
          state: widget.state.history,
          counterpartPlayerId: relation.counterpartPlayerId,
          onLoad: ({bool earlier = false}) => widget.onInspectHistory!(
            relation.counterpartPlayerId,
            earlier: earlier,
          ),
        ),
    ],
  );

  Widget _actions(DiplomacyCopy copy, bool enabled) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AonwSpacing.sm,
    children: [
      if (widget.state.commandPending)
        AonwProgressIndicator(semanticLabel: copy.pending, compact: true),
      if (widget.state.failure case final failure?)
        Text(
          copy.failure(failure),
          key: const ValueKey('diplomacy-error'),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      _DiplomacyComposer(
        key: ValueKey((_target, widget.initialTrade)),
        initialTargetPlayerId: _target,
        playerNames: widget.playerNames,
        initialTrade: widget.initialTrade,
        relations: widget.view.relations,
        enabled: enabled,
        onAction: widget.onAction,
        tradeOffers: widget.state.tradeOffers,
        onInspectTradeOffers: widget.onInspectTradeOffers,
      ),
      if (_relation != null) ...[
        const SizedBox(height: 6),
        DiplomacySectionHeading(copy.proposals),
        for (final proposal in widget.view.proposals)
          if (_between(proposal.fromPlayerId, proposal.toPlayerId))
            DiplomacyProposalCard(
              actorPlayerId: widget.actorPlayerId,
              playerNames: widget.playerNames,
              proposal: proposal,
              enabled: enabled,
              onAction: widget.onAction,
            ),
      ],
    ],
  );

  Widget _contactSelector(DiplomacyCopy copy) =>
      DropdownButtonFormField<String>(
        key: ValueKey(('diplomacy-contact', _relation?.counterpartPlayerId)),
        initialValue: _relation?.counterpartPlayerId,
        isExpanded: true,
        itemHeight: null,
        decoration: InputDecoration(labelText: copy.target),
        items: [
          for (final relation in widget.view.relations)
            DropdownMenuItem(
              value: relation.counterpartPlayerId,
              child: Text(
                copy.participant(
                  relation.counterpartPlayerId,
                  widget.playerNames,
                ),
              ),
            ),
        ],
        onChanged: widget.state.commandPending
            ? null
            : (value) {
                setState(() => _target = value);
                _loadContactQueries();
              },
      );

  Widget _heading(String label) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 8),
    child: DiplomacySectionHeading(label),
  );

  List<Widget> _conversation(DiplomacyCopy copy, bool enabled) => [
    _heading(copy.messages),
    for (final message in widget.view.messages)
      if (_between(message.fromPlayerId, message.toPlayerId))
        DiplomacyMessageCard(
          actorPlayerId: widget.actorPlayerId,
          playerNames: widget.playerNames,
          message: message,
          enabled: enabled,
          onAction: widget.onAction,
        ),
    _heading(copy.agreements),
    for (final agreement in widget.view.resourceTradeAgreements)
      if (_between(agreement.exporterPlayerId, agreement.importerPlayerId))
        _AgreementCard(agreement: agreement, playerNames: widget.playerNames),
  ];

  bool _between(String first, String second) =>
      first == widget.actorPlayerId && second == _target ||
      second == widget.actorPlayerId && first == _target;
}
