part of 'diplomacy_overlay.dart';

final class DiplomacyPanel extends StatefulWidget {
  const DiplomacyPanel({
    required this.actorPlayerId,
    required this.view,
    required this.state,
    required this.onAction,
    this.playerNames = const {},
    this.initialTargetPlayerId,
    this.initialTrade = false,
    this.readOnly = false,
    this.historyScope,
    this.onInspectHistory,
    super.key,
  });
  final String actorPlayerId;
  final DiplomacyView view;
  final DiplomacyState state;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final bool initialTrade;
  final bool readOnly;
  final Object? historyScope;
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
    _loadHistory();
  }

  @override
  void didUpdateWidget(covariant DiplomacyPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.actorPlayerId != widget.actorPlayerId ||
        oldWidget.initialTargetPlayerId != widget.initialTargetPlayerId) {
      _target =
          widget.initialTargetPlayerId ??
          widget.view.relations.firstOrNull?.counterpartPlayerId;
      _loadHistory();
    } else if (oldWidget.historyScope != widget.historyScope ||
        oldWidget.view.relationWith(_target ?? '') == null &&
            _relation != null) {
      _loadHistory();
    }
  }

  DiplomaticRelationView? get _relation =>
      widget.view.relationWith(_target ?? '');

  void _loadHistory() {
    final generation = ++_loadGeneration;
    final target = _relation?.counterpartPlayerId;
    if (target == null || widget.onInspectHistory == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          generation == _loadGeneration &&
          _relation?.counterpartPlayerId == target) {
        widget.onInspectHistory!(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = DiplomacyCopy.of(context);
    final enabled = !widget.readOnly && !widget.state.commandPending;
    final relation = _relation;
    return ListView(
      key: const ValueKey('diplomacy-content'),
      children: [
        KeyedSubtree(
          key: const ValueKey('diplomacy-target'),
          child: _contactSelector(copy),
        ),
        if (relation == null) Text(copy.noContacts),
        if (relation != null) ...[
          _RelationCard(relation: relation, playerNames: widget.playerNames),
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
          enabled: enabled && relation != null,
          onAction: widget.onAction,
        ),
        if (relation != null) ..._conversation(context, copy, enabled),
      ],
    );
  }

  Widget _contactSelector(DiplomacyCopy copy) =>
      DropdownButtonFormField<String>(
        key: ValueKey(('diplomacy-contact', _relation?.counterpartPlayerId)),
        initialValue: _relation?.counterpartPlayerId,
        isExpanded: true,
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
                _loadHistory();
              },
      );

  List<Widget> _conversation(
    BuildContext context,
    DiplomacyCopy copy,
    bool enabled,
  ) => [
    _heading(context, copy.proposals),
    for (final proposal in widget.view.proposals)
      if (_between(proposal.fromPlayerId, proposal.toPlayerId))
        DiplomacyProposalCard(
          actorPlayerId: widget.actorPlayerId,
          playerNames: widget.playerNames,
          proposal: proposal,
          enabled: enabled,
          onAction: widget.onAction,
        ),
    _heading(context, copy.messages),
    for (final message in widget.view.messages)
      if (_between(message.fromPlayerId, message.toPlayerId))
        DiplomacyMessageCard(
          actorPlayerId: widget.actorPlayerId,
          playerNames: widget.playerNames,
          message: message,
          enabled: enabled,
          onAction: widget.onAction,
        ),
    _heading(context, copy.agreements),
    for (final agreement in widget.view.resourceTradeAgreements)
      if (_between(agreement.exporterPlayerId, agreement.importerPlayerId))
        _AgreementCard(agreement: agreement, playerNames: widget.playerNames),
  ];

  bool _between(String first, String second) =>
      first == widget.actorPlayerId && second == _target ||
      second == widget.actorPlayerId && first == _target;
}
