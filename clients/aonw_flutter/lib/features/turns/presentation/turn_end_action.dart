part of 'turn_hud.dart';

enum _EndTurnMode { waiting, ready, action }

final class _EndTurnAction extends StatefulWidget {
  const _EndTurnAction({
    required this.turn,
    required this.turnMode,
    required this.action,
    required this.onPressed,
    required this.aiTurn,
  });

  final RecipientTurnView turn;
  final MatchTurnModeView turnMode;
  final TurnActionState action;
  final Future<void> Function() onPressed;
  final LocalAiTurnState aiTurn;

  @override
  State<_EndTurnAction> createState() => _EndTurnActionState();
}

final class _EndTurnActionState extends State<_EndTurnAction>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  var _activationPending = false;
  var _focused = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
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
    if (previous != current &&
        current == _EndTurnMode.ready &&
        !MediaQuery.disableAnimationsOf(context)) {
      unawaited(HapticFeedback.mediumImpact());
    }
    _syncPulse();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  _EndTurnMode _mode(_EndTurnAction value) {
    if (value.action.inFlight ||
        value.aiTurn.blocksGameplay ||
        value.turn.ownSubmitted ||
        value.turn.ownState != RecipientTurnStateView.active ||
        value.turn.outcome.isTerminal) {
      return _EndTurnMode.waiting;
    }
    if (value.turn.canEndTurn) return _EndTurnMode.ready;
    return _EndTurnMode.action;
  }

  bool get _canActivate =>
      !_activationPending && _mode(widget) != _EndTurnMode.waiting;

  Future<void> _activate() async {
    if (!_canActivate) return;
    setState(() => _activationPending = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) setState(() => _activationPending = false);
    }
  }

  void _syncPulse() {
    final shouldPulse =
        widget.turn.pendingAction != null &&
        _mode(widget) != _EndTurnMode.waiting &&
        !widget.turn.outcome.isTerminal &&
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
  Widget build(BuildContext context) {
    final mode = _mode(widget);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AonwMotion.scene;
    final visual = _EndTurnVisual.resolve(context, widget, mode);
    final button = _button(duration: duration, visual: visual, mode: mode);
    return FocusTraversalOrder(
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
              child: AnimatedOpacity(
                duration: duration,
                opacity: mode == _EndTurnMode.waiting ? 0.62 : 1,
                child: widget.turn.pendingAction == null
                    ? button
                    : AnimatedBuilder(
                        animation: _pulse,
                        child: button,
                        builder: (context, child) => CustomPaint(
                          foregroundPainter: _PulsingBorderPainter(
                            progress: _pulse.value,
                            color: visual.glow,
                          ),
                          child: child,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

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

  Widget _button({
    required Duration duration,
    required _EndTurnVisual visual,
    required _EndTurnMode mode,
  }) => AnimatedContainer(
    duration: duration,
    curve: AonwMotion.stateChange,
    width: 136 * MediaQuery.textScalerOf(context).scale(11) / 11,
    constraints: const BoxConstraints(minHeight: 48),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: visual.gradient,
      ),
      borderRadius: BorderRadius.circular(AonwRadii.button),
      border: Border.all(
        color: _focused
            ? Theme.of(context).colorScheme.onSurface
            : visual.border,
        width: _focused ? 2.5 : 1.4,
      ),
      boxShadow: mode == _EndTurnMode.waiting
          ? null
          : [
              BoxShadow(
                color: visual.glow.withAlpha(96),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
    ),
    child: _label(visual),
  );

  Widget _label(_EndTurnVisual visual) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    children: [
      AonwToolbarIcon(visual.icon, size: 20, color: visual.foreground),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          visual.label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: visual.foreground,
            fontFamily: AonwTypography.headingFamily,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            fontFeatures: AonwTypography.tabularFigures,
          ),
        ),
      ),
    ],
  );
}

final class _EndTurnVisual {
  const _EndTurnVisual({
    required this.gradient,
    required this.border,
    required this.glow,
    required this.foreground,
    required this.label,
    required this.tooltip,
    required this.icon,
  });

  final List<Color> gradient;
  final Color border;
  final Color glow;
  final Color foreground;
  final String label;
  final String tooltip;
  final AonwToolbarIconData icon;

  factory _EndTurnVisual.resolve(
    BuildContext context,
    _EndTurnAction action,
    _EndTurnMode mode,
  ) => switch (mode) {
    _EndTurnMode.waiting => _EndTurnVisual(
      gradient: [
        Color.lerp(AonwColorTokens.surface.withAlpha(150), Colors.white, 0.08)!,
        AonwColorTokens.surface.withAlpha(150),
      ],
      border: const Color(0xFF555566).withAlpha(210),
      glow: const Color(0xFF555566),
      foreground: const Color(0xFF555566),
      label: action.action.inFlight || action.aiTurn.inFlight
          ? context.aonwL10n.turnText(
              action.turnMode == MatchTurnModeView.simultaneous
                  ? 'actionSubmitting'
                  : 'actionEnding',
            )
          : _turnStatus(context.aonwL10n, action.turn),
      tooltip: _turnStatus(context.aonwL10n, action.turn),
      icon: AonwToolbarIconData.hourglass,
    ),
    _EndTurnMode.ready => _EndTurnVisual(
      gradient: const [Color(0xFFD2A856), Color(0xFFB68838)],
      border: AonwColorTokens.copperDeep,
      glow: AonwColorTokens.copper,
      foreground: AonwColorTokens.background,
      label: _endTurnLabel(context, action),
      tooltip: _endTurnLabel(context, action),
      icon: AonwToolbarIconData.checkCircle,
    ),
    _EndTurnMode.action => _EndTurnVisual(
      gradient: [
        Color.lerp(AonwColorTokens.surface.withAlpha(222), Colors.white, 0.08)!,
        AonwColorTokens.surface.withAlpha(222),
      ],
      border: AonwColorTokens.brandLight.withAlpha(210),
      glow: AonwColorTokens.brandLight,
      foreground: AonwColorTokens.brandLight,
      label: _turnStatus(context.aonwL10n, action.turn),
      tooltip: _turnStatus(context.aonwL10n, action.turn),
      icon: AonwToolbarIconData.arrowRight,
    ),
  };
}

final class _PulsingBorderPainter extends CustomPainter {
  const _PulsingBorderPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = Curves.easeInOut.transform(progress);
    final rect = BorderRadius.circular(
      AonwRadii.button,
    ).toRRect((Offset.zero & size).deflate(1.2 + pulse * 0.2));
    canvas
      ..drawRRect(
        rect,
        Paint()
          ..color = color.withAlpha((42 + pulse * 74).round())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4 + pulse * 2.6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawRRect(
        rect,
        Paint()
          ..color = Color.lerp(
            color,
            Colors.white,
            0.16,
          )!.withAlpha((188 + pulse * 56).round())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7 + pulse,
      );
  }

  @override
  bool shouldRepaint(covariant _PulsingBorderPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

String _endTurnLabel(BuildContext context, _EndTurnAction action) =>
    context.aonwL10n.turnText(
      action.turnMode == MatchTurnModeView.simultaneous
          ? 'actionSubmit'
          : 'actionEnd',
    );
