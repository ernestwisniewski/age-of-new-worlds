part of 'turn_hud.dart';

enum _EndTurnMode { waiting, ready, action }

final class _EndTurnAction extends StatefulWidget {
  const _EndTurnAction({
    required this.turn,
    required this.turnMode,
    required this.action,
    required this.onPressed,
    required this.aiTurn,
    this.pendingWork,
    this.recipient,
    this.currentActionIndex = -1,
    this.workLoading = false,
    this.hasPrimaryManualDecision = false,
    this.primaryManualDecisionTooltip,
    this.onSelectTurnAction,
    super.key,
  });

  final RecipientTurnView turn;
  final MatchTurnModeView turnMode;
  final TurnActionState action;
  final Future<void> Function() onPressed;
  final LocalAiTurnState aiTurn;
  final PendingTurnActionsView? pendingWork;
  final PlayerMapView? recipient;
  final int currentActionIndex;

  PendingTurnActionView? get nextTarget {
    final actions = pendingWork?.actions;
    if (actions == null || actions.isEmpty || hasPrimaryManualDecision) {
      return null;
    }
    final index = currentActionIndex;
    return actions[index < 0 || index >= actions.length
        ? 0
        : (index + 1) % actions.length];
  }

  final bool workLoading;
  final bool hasPrimaryManualDecision;
  final String? primaryManualDecisionTooltip;
  final ValueChanged<PendingTurnActionView>? onSelectTurnAction;

  @override
  State<_EndTurnAction> createState() => _EndTurnActionState();
}

final class _EndTurnActionState extends State<_EndTurnAction>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  var _activationPending = false;
  var _focused = false;
  var _pulseRequested = false;
  String? _lastWorkActor;
  int? _lastWorkTurn;
  int? _lastResolvedCount;

  List<PendingTurnActionView> get _options =>
      widget.pendingWork?.actions ?? const [];

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _rememberWork(_mode(widget));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant _EndTurnAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = _mode(oldWidget);
    final current = _mode(widget);
    _rememberWork(current);
    if (previous != current && !MediaQuery.disableAnimationsOf(context)) {
      if (current == _EndTurnMode.ready) {
        unawaited(HapticFeedback.mediumImpact());
      } else if (current == _EndTurnMode.action &&
          previous == _EndTurnMode.waiting) {
        unawaited(HapticFeedback.selectionClick());
      }
    }
    _syncPulse();
  }

  void _rememberWork(_EndTurnMode mode) {
    final actor =
        widget.recipient?.actorPlayerId ?? widget.pendingWork?.actorPlayerId;
    if (_lastWorkTurn != widget.turn.number ||
        (actor != null && actor != _lastWorkActor)) {
      _lastResolvedCount = null;
      _pulseRequested = false;
    }
    _lastWorkTurn = widget.turn.number;
    if (actor != null) _lastWorkActor = actor;
    if (mode == _EndTurnMode.waiting) {
      _pulseRequested = false;
      return;
    }
    if (widget.pendingWork == null) return;
    final count = _options.length;
    if (count == 0) {
      _pulseRequested = false;
    } else if (_lastResolvedCount != null && count < _lastResolvedCount!) {
      _pulseRequested = true;
    }
    _lastResolvedCount = count;
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  _EndTurnMode _mode(_EndTurnAction value) {
    if (_waiting(value)) return _EndTurnMode.waiting;
    if (value.hasPrimaryManualDecision) return _EndTurnMode.action;
    if ((value.pendingWork?.actions.isNotEmpty ?? false) ||
        (value.pendingWork == null && value.recipient != null)) {
      return _EndTurnMode.action;
    }
    return value.turn.canEndTurn ? _EndTurnMode.ready : _EndTurnMode.action;
  }

  bool _waiting(_EndTurnAction value) =>
      value.workLoading ||
      value.action.inFlight ||
      value.aiTurn.blocksGameplay ||
      value.turn.ownSubmitted ||
      value.turn.ownState != RecipientTurnStateView.active ||
      value.turn.outcome.isTerminal;

  bool get _canActivate =>
      mounted &&
      !_activationPending &&
      _mode(widget) != _EndTurnMode.waiting &&
      (widget.pendingWork?.canActivate ?? true);

  Future<void> _activate() async {
    if (!_canActivate) return;
    setState(() {
      _activationPending = true;
      _pulseRequested = false;
    });
    _syncPulse();
    try {
      await widget.onPressed();
    } finally {
      if (mounted) setState(() => _activationPending = false);
    }
  }

  void _select(PendingTurnActionView target) {
    if (!_canActivate) return;
    setState(() => _pulseRequested = false);
    _syncPulse();
    widget.onSelectTurnAction?.call(target);
  }

  void _syncPulse() {
    final shouldPulse =
        _pulseRequested &&
        _mode(widget) == _EndTurnMode.action &&
        !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    if (shouldPulse && !_pulse.isAnimating) {
      unawaited(_pulse.repeat(reverse: true));
    } else if (!shouldPulse && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildCommand);

  Widget _buildCommand(BuildContext context, BoxConstraints constraints) {
    final mode = _mode(widget);
    final scale = MediaQuery.textScalerOf(context).scale(11) / 11;
    final showMenu =
        mode == _EndTurnMode.action &&
        _options.isNotEmpty &&
        widget.onSelectTurnAction != null;
    final compact = _isCompact(context, constraints.maxWidth, scale, showMenu);
    final visual = _EndTurnVisual.resolve(context, widget, mode);
    final card = MapBottomDockLayout.of(context)?.card == true;
    final splitCard = card && showMenu;
    final width = card
        ? constraints.maxWidth -
              (showMenu ? _EndTurnActionMenu.cardWidth(scale) : 0)
        : _commandWidth(constraints.maxWidth, compact, scale, showMenu);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: splitCard
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: [
        // The previous animated width can exceed the new dock on rotation.
        Flexible(child: _mainSegment(visual, compact, width, showMenu)),
        if (showMenu)
          _EndTurnActionMenu(
            compact: compact,
            scale: scale,
            visual: visual,
            options: _options,
            recipient: widget.recipient,
            currentIndex: widget.currentActionIndex,
            enabled: _canActivate,
            onSelected: _select,
            preview: _preview,
          ),
      ],
    );
    return _commandFrame(visual, mode, content, splitCard: splitCard);
  }

  bool _isCompact(
    BuildContext context,
    double available,
    double scale,
    bool showMenu,
  ) =>
      MapBottomDockLayout.isShortLandscape(context) ||
      MediaQuery.sizeOf(context).width < 360 ||
      (136 + (showMenu ? 50 : 0)) * scale > available;

  Widget _commandFrame(
    _EndTurnVisual visual,
    _EndTurnMode mode,
    Widget content, {
    required bool splitCard,
  }) {
    if (splitCard) {
      // When the label wraps, the menu should still use the full row height.
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: _focused ? Border.all(color: AonwMapStyle.gold) : null,
        ),
        child: IntrinsicHeight(child: content),
      );
    }
    return AnimatedOpacity(
      duration: _duration,
      opacity: mode == _EndTurnMode.waiting ? 0.9 : 1,
      child: _EndTurnBorder(
        visual: visual,
        paintShadow:
            mode != _EndTurnMode.waiting && !AonwHudFrame.reservesMenu(context),
        focused: _focused,
        pulse: _pulse,
        child: content,
      ),
    );
  }

  double _commandWidth(
    double available,
    bool compact,
    double scale,
    bool joined,
  ) {
    final menu = joined ? _EndTurnActionMenu.width(compact, scale) : 0.0;
    final preferred = joined
        ? (AonwHudFrame.reservesMenu(context) ? 168.0 : 184.0)
        : (compact ? 96.0 : 136.0);
    return (preferred * scale).clamp(
      48.0,
      (available - menu).clamp(48.0, double.infinity),
    );
  }

  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : AonwMotion.scene;

  PendingTurnActionView? get _preview =>
      _options.length == 1 && widget.currentActionIndex == 0
      ? null
      : widget.nextTarget;

  Widget _mainSegment(
    _EndTurnVisual visual,
    bool compact,
    double width,
    bool joined,
  ) => FocusTraversalOrder(
    order: const NumericFocusOrder(3),
    child: Tooltip(
      message: visual.tooltip,
      child: Semantics(
        button: true,
        enabled: _canActivate,
        label: visual.tooltip,
        child: _interactive(
          GestureDetector(
            key: const ValueKey('end-turn'),
            behavior: HitTestBehavior.opaque,
            onTap: _canActivate ? _activate : null,
            child: _EndTurnMainSurface(
              compact: compact,
              width: width,
              joined: joined,
              duration: _duration,
              visual: visual,
              preview: joined || _mode(widget) != _EndTurnMode.action
                  ? null
                  : _preview,
              recipient: widget.recipient,
            ),
          ),
        ),
      ),
    ),
  );

  Widget _interactive(Widget child) => FocusableActionDetector(
    enabled: _canActivate,
    mouseCursor: _canActivate
        ? SystemMouseCursors.click
        : SystemMouseCursors.basic,
    onShowFocusHighlight: (focused) => setState(() => _focused = focused),
    actions: {
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (_) {
          unawaited(_activate());
          return null;
        },
      ),
    },
    child: child,
  );
}
