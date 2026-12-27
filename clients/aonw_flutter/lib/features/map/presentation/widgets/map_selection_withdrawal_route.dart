part of 'map_selection_overlay.dart';

extension _WithdrawalFallback on MapSelectionOverlay {
  _WithdrawalTileHint? _withdrawalFallback(GameSessionReady ready) {
    if (interaction.movementError != null) return null;
    final options = WithdrawalOptions.forSelection(
      map: scene.map,
      player: scene.player,
      interaction: interaction,
      knownBlocked: true,
    );
    if (options == null) return null;
    final ranking = WithdrawalRouteRanking(
      turn: scene.player.turn,
      originCity: options.city,
      zones: options.zones,
      threats: options.threats,
    );
    final route = interaction.currentRouteFor(scene.player);
    if (interaction.withdrawalSuggested && route != null) {
      return _WithdrawalTileHint(
        _WithdrawalPlan(
          assessment: ranking.assess(route),
          focusNode: withdrawalFocus,
          onFocus: _focusPreview(ready),
        ),
        assessed: true,
      );
    }
    return _WithdrawalTileHint(
      _WithdrawalSearch(
        key: ObjectKey(interaction),
        overlay: this,
        ready: ready,
        options: options,
        ranking: ranking,
      ),
      multiline: true,
    );
  }
}

final class _SpentWithdrawal extends StatelessWidget {
  const _SpentWithdrawal();

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return _WithdrawalSurface(
      color: AonwColorTokens.warning,
      help: l10n.moveRejectedMovementInsufficient,
      content: _WithdrawalMessage(
        icon: Icons.hourglass_empty_rounded,
        title: l10n.withdrawalNoTile,
        detail: l10n.moveRejectedMovementInsufficient,
      ),
    );
  }
}

final class _WithdrawalSearch extends StatefulWidget {
  const _WithdrawalSearch({
    required this.overlay,
    required this.ready,
    required this.options,
    required this.ranking,
    super.key,
  });

  final MapSelectionOverlay overlay;
  final GameSessionReady ready;
  final WithdrawalOptions options;
  final WithdrawalRouteRanking ranking;

  @override
  State<_WithdrawalSearch> createState() => _WithdrawalSearchState();
}

final class _WithdrawalSearchState extends State<_WithdrawalSearch> {
  bool _checking = false;
  WithdrawalRouteResult? _result;

  Future<void> _search() async {
    if (_checking || !mounted) return;
    final overlay = widget.overlay;
    final controller = overlay.controller;
    final focused = overlay.withdrawalFocus?.hasFocus ?? false;
    setState(() {
      _checking = true;
      _result = null;
    });
    final result = await controller.previewWithdrawalRoute(
      widget.ready,
      widget.options.targets,
      widget.ranking.compare,
    );
    if (result == WithdrawalRouteResult.previewed) {
      final ready = controller.state;
      if (ready is GameSessionReady && ready.interaction.withdrawalSuggested) {
        final route = ready.interaction.currentRouteFor(ready.recipient);
        if (route != null) {
          overlay.onFocusWithdrawal?.call(route.target, focused);
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _checking = false;
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final block = widget.options.block;
    final canSearch =
        block != WithdrawalBlock.noVisibleMove &&
        widget.ready.interaction.route == null &&
        _result != WithdrawalRouteResult.unavailable;
    final label = _checking
        ? l10n.withdrawalFindingRoute
        : l10n.withdrawalFindRoute;
    final note = switch (_result) {
      WithdrawalRouteResult.unavailable => l10n.withdrawalNoRoute,
      WithdrawalRouteResult.failed => l10n.withdrawalRouteFailed,
      _ => null,
    };
    return _WithdrawalSurface(
      color: AonwColorTokens.warning,
      help: block == WithdrawalBlock.noVisibleMove
          ? l10n.withdrawalTileHelp
          : l10n.withdrawalPlanHelp,
      focusNode: widget.overlay.withdrawalFocus,
      action: label,
      onPreview: canSearch ? _search : null,
      content: _WithdrawalMessage(
        icon: Icons.info_outline,
        title: note ?? l10n.withdrawalNoTile,
        detail: l10n.withdrawalBlockReason(block.name),
        action: canSearch ? label : null,
        busy: _checking,
      ),
    );
  }
}

final class _WithdrawalPlan extends StatelessWidget {
  const _WithdrawalPlan({
    required this.assessment,
    required this.onFocus,
    required this.focusNode,
  });

  final WithdrawalAssessment assessment;
  final VoidCallback? onFocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final city = assessment.city;
    final risk = assessment.risk;
    final color = switch (risk) {
      WithdrawalDeadlineRisk.low => MapPalette.withdrawalTarget,
      WithdrawalDeadlineRisk.tight => AonwColorTokens.warning,
      WithdrawalDeadlineRisk.high => AonwMapStyle.dangerText,
    };
    return _WithdrawalSurface(
      key: const ValueKey('withdrawal-suggested-route'),
      color: color,
      help: l10n.withdrawalPlanHelp,
      focusNode: focusNode,
      action: l10n.withdrawalPreviewFocus,
      onPreview: onFocus,
      content: _WithdrawalMessage(
        icon: risk == WithdrawalDeadlineRisk.low
            ? Icons.route_rounded
            : Icons.warning_amber_rounded,
        title: l10n.withdrawalPlanRisk(risk.name),
        detail: l10n.withdrawalPlanTiming(
          city.name,
          assessment.exitTurn,
          city.due,
        ),
        color: color,
        note: switch (assessment.firstThreatTurn) {
          final turn? => l10n.withdrawalPlanThreat(turn),
          null => null,
        },
        locate: true,
      ),
    );
  }
}

final class _WithdrawalMessage extends StatelessWidget {
  const _WithdrawalMessage({
    required this.icon,
    required this.title,
    required this.detail,
    this.color = AonwColorTokens.warning,
    this.note,
    this.action,
    this.busy = false,
    this.locate = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Color color;
  final String? note;
  final String? action;
  final bool busy;
  final bool locate;

  @override
  Widget build(BuildContext context) {
    // Put the control first when only the top of the scrollable details is visible.
    final actionFirst = _WithdrawalTileHint.useDetails(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AonwSpacing.xs,
        children: [
          if (actionFirst && action != null) _actionLabel(action!),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AonwSpacing.sm,
            children: [
              Icon(icon, size: 18, color: color),
              Flexible(
                child: Text(
                  title,
                  style: AonwTextStyles.bodyStrong.copyWith(color: color),
                ),
              ),
              if (locate)
                Icon(Icons.my_location_rounded, size: 16, color: color),
            ],
          ),
          Text(
            detail,
            style: AonwTextStyles.body.copyWith(
              color: AonwColorTokens.textPrimary,
            ),
          ),
          if (note case final text?)
            Text(
              text,
              style: AonwTextStyles.bodyStrong.copyWith(
                color: AonwColorTokens.warning,
              ),
            ),
          if (!actionFirst && action != null) _actionLabel(action!),
        ],
      ),
    );
  }

  Widget _actionLabel(String label) => Row(
    key: const ValueKey('withdrawal-find-route'),
    mainAxisSize: MainAxisSize.min,
    spacing: AonwSpacing.xs,
    children: [
      Icon(
        busy ? Icons.hourglass_top_rounded : Icons.route_rounded,
        color: AonwMapStyle.gold,
        size: 17,
      ),
      Flexible(
        child: Text(
          label,
          style: AonwTextStyles.bodyStrong.copyWith(color: AonwMapStyle.gold),
        ),
      ),
      if (!busy)
        const Icon(
          Icons.chevron_right_rounded,
          size: 18,
          color: AonwMapStyle.gold,
        ),
    ],
  );
}
