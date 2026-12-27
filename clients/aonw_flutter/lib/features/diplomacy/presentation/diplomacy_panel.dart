part of 'diplomacy_overlay.dart';

final class DiplomacyPanel extends StatefulWidget {
  const DiplomacyPanel({
    required this.actorPlayerId,
    required this.view,
    required this.state,
    required this.onAction,
    this.currentTurn,
    this.onClose,
    this.returnButton,
    this.playerNames = const {},
    this.initialTargetPlayerId,
    this.initialTrade = false,
    this.initialTruce = false,
    this.readOnly = false,
    this.inspectionScope,
    this.onInspectHistory,
    this.onInspectTradeOffers,
    super.key,
  }) : assert(!initialTrade || !initialTruce);
  final VoidCallback? onClose;
  final Widget? returnButton;
  final String actorPlayerId;
  final int? currentTurn;
  final DiplomacyView view;
  final DiplomacyState state;
  final ValueChanged<DiplomacyActionView> onAction;
  final Map<String, String> playerNames;
  final String? initialTargetPlayerId;
  final bool initialTrade;
  final bool initialTruce;
  final bool readOnly;
  final ValueChanged<String>? onInspectTradeOffers;
  final Object? inspectionScope;
  final void Function(String counterpart, {bool earlier})? onInspectHistory;

  @override
  State<DiplomacyPanel> createState() => _DiplomacyPanelState();
}

final class _DiplomacyPanelState extends State<DiplomacyPanel> {
  late String? _target = _initialTarget;
  var _loadGeneration = 0;

  // A truce belongs to a specific opponent, never to the first contact.
  String? get _initialTarget => widget.initialTruce
      ? widget.initialTargetPlayerId
      : widget.initialTargetPlayerId ??
            widget.view.relations.firstOrNull?.counterpartPlayerId;

  bool get _truceTarget =>
      widget.initialTruce && _target == widget.initialTargetPlayerId;

  @override
  void initState() {
    super.initState();
    _loadContactQueries();
  }

  @override
  void didUpdateWidget(covariant DiplomacyPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_target == null ||
        oldWidget.actorPlayerId != widget.actorPlayerId ||
        oldWidget.initialTruce != widget.initialTruce ||
        oldWidget.initialTargetPlayerId != widget.initialTargetPlayerId) {
      _target = _initialTarget;
      _loadContactQueries();
    } else if (oldWidget.inspectionScope != widget.inspectionScope ||
        oldWidget.view.relationWith(_target ?? '') == null &&
            _relation != null) {
      _loadContactQueries();
    }
  }

  DiplomaticRelationView? get _relation => _target == widget.actorPlayerId
      ? null
      : widget.view.relationWith(_target ?? '');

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
    final empty = widget.view.relations.isEmpty;
    final content = ListView(
      key: const ValueKey('diplomacy-content'),
      shrinkWrap: empty,
      padding: const EdgeInsets.all(AonwSpacing.md),
      children: [
        if (empty)
          _empty(copy)
        else ...[
          KeyedSubtree(
            key: const ValueKey('diplomacy-target'),
            child: _contactSelector(copy),
          ),
          const SizedBox(height: 14),
          _overview(copy, relation, enabled),
          if (relation != null) ..._conversation(copy, enabled),
        ],
      ],
    );
    final onClose = widget.onClose;
    if (onClose == null) return content;
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DiplomacyHeader(
            onClose: onClose,
            returnButton: widget.returnButton,
            subtitle: relation == null
                ? null
                : '${copy.participant(relation.counterpartPlayerId, widget.playerNames)} · ${copy.name(relation.status)}',
          ),
          const AonwGoldDivider(),
          Flexible(child: content),
        ],
      ),
    );
  }

  Widget _empty(DiplomacyCopy copy) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AonwSpacing.lg),
    child: Column(
      spacing: AonwSpacing.md,
      children: [
        const AonwToolbarIcon(
          AonwToolbarIconData.diplomacy,
          color: AonwColorTokens.brand,
          size: 32,
        ),
        Text(copy.noContacts, style: AonwTextStyles.bodyStrong),
      ],
    ),
  );

  Widget _overview(
    DiplomacyCopy copy,
    DiplomaticRelationView? relation,
    bool enabled,
  ) => LayoutBuilder(
    builder: (context, bounds) {
      if (_truceTarget &&
          relation?.status != DiplomaticRelationStatusView.war) {
        return relation == null
            ? Text(copy.noContacts)
            : _relationship(relation);
      }
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final wide = bounds.maxWidth >= 680 * scale.clamp(1, 2);
      final width = wide ? (bounds.maxWidth - 14) / 2 : bounds.maxWidth;
      final actions = SizedBox(
        width: width,
        child: _actions(copy, enabled && relation != null),
      );
      // Keep the draft and contact queries mounted across orientation changes.
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          if (_truceTarget) actions,
          SizedBox(
            width: width,
            child: relation == null
                ? Text(copy.noContacts)
                : _relationship(relation),
          ),
          if (!_truceTarget) actions,
        ],
      );
    },
  );

  Widget _relationship(DiplomaticRelationView relation) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      _RelationCard(relation: relation, currentTurn: widget.currentTurn),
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

  Widget _actions(DiplomacyCopy copy, bool enabled) {
    final proposals = widget.view.proposals.where(
      (offer) => _between(offer.fromPlayerId, offer.toPlayerId),
    );
    final hasTruce =
        _truceTarget &&
        proposals.any(
          (offer) => offer.kind == DiplomaticProposalKindView.truce,
        );
    return Column(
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
        if (!widget.initialTrade) ..._proposals(copy, enabled, proposals),
        if (!hasTruce) _composer(enabled),
        if (widget.initialTrade) ..._proposals(copy, enabled, proposals),
      ],
    );
  }

  Widget _composer(bool enabled) {
    final action = _truceTarget
        ? _ComposerAction.truceProposal
        : widget.initialTrade
        ? _ComposerAction.resourceTrade
        : _ComposerAction.declareWar;
    return _DiplomacyComposer(
      key: ValueKey((widget.actorPlayerId, _target, action)),
      initialTargetPlayerId: _target,
      playerNames: widget.playerNames,
      initialAction: action,
      relations: widget.view.relations,
      enabled: enabled,
      onAction: widget.onAction,
      tradeOffers: widget.state.tradeOffers,
      onInspectTradeOffers: widget.onInspectTradeOffers,
    );
  }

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
          enabled: enabled,
          onAction: widget.onAction,
        ),
    ];
  }

  Widget _contactSelector(DiplomacyCopy copy) =>
      DropdownButtonFormField<String>(
        key: ValueKey(('diplomacy-contact', _relation?.counterpartPlayerId)),
        initialValue: _relation?.counterpartPlayerId,
        isExpanded: true,
        itemHeight: null,
        decoration: _diplomacyField(copy.target),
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

  List<Widget> _conversation(DiplomacyCopy copy, bool enabled) {
    final messages = widget.view.messages.where(
      (message) => _between(message.fromPlayerId, message.toPlayerId),
    );
    final agreements = widget.view.resourceTradeAgreements.where(
      (deal) => _between(deal.exporterPlayerId, deal.importerPlayerId),
    );
    bool incoming(DiplomaticMessageView message) =>
        message.toPlayerId == widget.actorPlayerId && message.awaitingResponse;
    return [
      if (messages.isNotEmpty) _heading(copy.messages),
      for (final message
          in messages
              .where(incoming)
              .followedBy(messages.where((message) => !incoming(message))))
        DiplomacyMessageCard(
          actorPlayerId: widget.actorPlayerId,
          playerNames: widget.playerNames,
          message: message,
          enabled: enabled,
          onAction: widget.onAction,
        ),
      if (agreements.isNotEmpty) _heading(copy.agreements),
      for (final agreement in agreements)
        _AgreementCard(agreement: agreement, playerNames: widget.playerNames),
    ];
  }

  bool _between(String first, String second) =>
      first == widget.actorPlayerId && second == _target ||
      second == widget.actorPlayerId && first == _target;
}
