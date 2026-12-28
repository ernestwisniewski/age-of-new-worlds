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
    this.initialPurchase,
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
  final MapResource? initialPurchase;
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
  _ContactFilter? _filter;
  _ContactFilter? _section;

  bool get _showRepliesFirst => _section == _ContactFilter.replies;
  bool get _showTreatiesFirst => _section == _ContactFilter.treaties;

  late List<DiplomacyContact> _contacts = _summarize();

  List<DiplomacyContact> _summarize() => DiplomacyContact.summarize(
    widget.view,
    widget.actorPlayerId,
    widget.currentTurn,
  );

  // A truce belongs to a specific opponent, never to the first contact.
  String? get _initialTarget => widget.initialTruce
      ? widget.initialTargetPlayerId
      : widget.initialTargetPlayerId ??
            widget.view.relations
                .where((row) => row.counterpartPlayerId != widget.actorPlayerId)
                .firstOrNull
                ?.counterpartPlayerId;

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
    final actorChanged = oldWidget.actorPlayerId != widget.actorPlayerId;
    _refreshContacts(oldWidget, actorChanged);
    if (_target == null ||
        actorChanged ||
        oldWidget.initialTrade != widget.initialTrade ||
        oldWidget.initialPurchase != widget.initialPurchase ||
        oldWidget.initialTruce != widget.initialTruce ||
        oldWidget.initialTargetPlayerId != widget.initialTargetPlayerId) {
      _filter = null;
      _section = null;
      _target = _initialTarget;
      _loadContactQueries();
    } else if (oldWidget.inspectionScope != widget.inspectionScope ||
        oldWidget.view.relationWith(_target ?? '') == null &&
            _relation != null) {
      _loadContactQueries();
    }
  }

  void _refreshContacts(DiplomacyPanel oldWidget, bool actorChanged) {
    if (actorChanged ||
        oldWidget.view != widget.view ||
        oldWidget.currentTurn != widget.currentTurn) {
      _contacts = _summarize();
      if (_contacts.isEmpty) _filter = null;
    }
  }

  void _changeFilter(_ContactFilter? value) => setState(() => _filter = value);

  void _selectContact(String id) {
    if (!mounted || widget.state.commandPending || _filter == null) return;
    if (!_contacts.any((row) => row.id == id && _filter!.includes(row))) return;
    final changed = _target != id;
    setState(() {
      _section = _filter;
      _target = id;
      _filter = null;
    });
    if (changed) _loadContactQueries();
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
    final enabled =
        _filter == null && !widget.readOnly && !widget.state.commandPending;
    final relation = _relation;
    final empty = _contacts.isEmpty;
    final details = ListView(
      key: const ValueKey('diplomacy-content'),
      shrinkWrap: empty,
      padding: const EdgeInsets.all(AonwSpacing.md),
      children: [
        if (empty)
          _empty(copy)
        else ...[
          _filters(),
          const SizedBox(height: 14),
          _overview(copy, relation, enabled),
          if (relation != null) ..._conversation(copy, enabled),
        ],
      ],
    );
    final content = _withDirectory(details);
    final onClose = widget.onClose;
    if (onClose == null) return content;
    return MapGamepadRegion(
      section: MapHudSection.globalActions,
      priority: MapGamepadPriority.panel,
      onCancel: _dismiss,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _dismiss},
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DiplomacyHeader(
              onClose: onClose,
              returnButton: _filter == null
                  ? widget.returnButton
                  : _backToContact(),
              subtitle: _filter != null
                  ? context.aonwL10n.diplomacyDirectory(_filter!.name)
                  : relation == null
                  ? null
                  : '${copy.participant(relation.counterpartPlayerId, widget.playerNames)} · ${copy.name(relation.status)}',
            ),
            const AonwGoldDivider(),
            Flexible(child: content),
          ],
        ),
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

  bool get _actionsFirst =>
      _showRepliesFirst || (_truceTarget && !_showTreatiesFirst);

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
        key: const ValueKey('diplomacy-actions'),
        width: width,
        child: _actions(copy, enabled && relation != null),
      );
      // Keep the draft and contact queries mounted across orientation changes.
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          if (_actionsFirst) actions,
          SizedBox(
            width: width,
            child: relation == null
                ? Text(copy.noContacts)
                : _relationship(relation),
          ),
          if (!_actionsFirst) actions,
        ],
      );
    },
  );

  Widget _relationship(DiplomaticRelationView relation) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      _RelationCard(relation: relation, currentTurn: widget.currentTurn),
      if (_showTreatiesFirst) ..._agreements(DiplomacyCopy.of(context)),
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
      (offer) =>
          _between(offer.fromPlayerId, offer.toPlayerId) &&
          _active(offer.expiresOnTurn),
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
        if (_showRepliesFirst)
          ..._pendingReplies(copy, enabled, proposals)
        else if (!widget.initialTrade)
          ..._proposals(copy, enabled, proposals),
        if (!hasTruce) _composer(enabled),
        if (_showRepliesFirst)
          ..._proposals(
            copy,
            enabled,
            proposals.where((p) => p.fromPlayerId == widget.actorPlayerId),
          )
        else if (widget.initialTrade)
          ..._proposals(copy, enabled, proposals),
      ],
    );
  }

  Widget _composer(bool enabled) {
    final action = _truceTarget
        ? _ComposerAction.truceProposal
        : widget.initialTrade
        ? _ComposerAction.resourceTrade
        : null;
    return _DiplomacyComposer(
      key: ValueKey((widget.actorPlayerId, _target, action)),
      initialTargetPlayerId: _target,
      playerNames: widget.playerNames,
      initialAction: action,
      initialPurchase: widget.initialPurchase,
      view: widget.view,
      actorPlayerId: widget.actorPlayerId,
      currentTurn: widget.currentTurn,
      inspectionScope: widget.inspectionScope,
      enabled: enabled,
      onAction: widget.onAction,
      tradeOffers: widget.state.tradeOffers,
      onInspectTradeOffers: widget.onInspectTradeOffers,
    );
  }
}
