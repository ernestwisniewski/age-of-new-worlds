part of 'map_selection_overlay.dart';

extension _MapSelectionAttackControls on _MapSelectionPanel {
  List<Widget> _attackActions(BuildContext context) {
    if (readOnly) return const [];
    final state = interaction.actionDeck;
    final attack = state?.loading == true ? null : state?.options?.attack;
    // Capability and current eligibility are separate native facts.
    if (attack?.supportsAttack == false) {
      return const [];
    }
    final l10n = context.aonwL10n;
    final label = l10n.combatAttackAction;
    final live = AonwHudFrame.reservesMenu(context);
    final count = attack?.targets.length ?? 0;
    final start = _commandsEnabled ? onStartAttackTargeting : null;
    return [
      AonwToolbarButton(
        key: const ValueKey('unit-attack-targeting'),
        label: label,
        tooltip: _attackTooltip(
          l10n,
          attack,
          live: live,
          enabled: start != null,
        ),
        icon: live
            ? AonwToolbarIconData.crossedSwords
            : AonwToolbarIconData.attack,
        color: AonwColorTokens.danger,
        prominent: onStartAttackTargeting != null && count > 0,
        disabledOpacity: 0.68,
        focusNode: attackFocusNode,
        badgeLabel: count > 0 ? '$count' : null,
        onPressed: start,
      ),
    ];
  }

  String _attackTooltip(
    AonwLocalizations l10n,
    UnitAttackOptionsView? attack, {
    required bool live,
    required bool enabled,
  }) {
    final label = l10n.combatAttackAction;
    if (attack?.rejectionCode case final code?) {
      final reason = combatFailureMessage(
        l10n,
        CombatFailureView.rejected(code),
      );
      return '$label · $reason';
    }
    if (!live) return label;
    if (!enabled) {
      final busy = interaction.actionDeck?.options?.hasCancelableOrder == true;
      return "$label · ${l10n.unitOrderHint(busy ? 'cancelFirst' : 'waiting')}";
    }
    return attack?.targets.isEmpty == true
        ? "$label · ${l10n.unitOrderHint('noTarget')}"
        : label;
  }
}

final class _AttackTargetingInstruction extends StatelessWidget {
  const _AttackTargetingInstruction({
    required this.selected,
    required this.noTargets,
  });

  final bool selected;
  final bool noTargets;

  String _message(BuildContext context) {
    final l10n = context.aonwL10n;
    if (selected) return l10n.combatAttackInstructionSelected;
    if (noTargets && AonwHudFrame.reservesMenu(context)) {
      return l10n.unitOrderHint('noTarget');
    }
    return l10n.combatAttackInstructionEmpty;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Text(
        _message(context),
        key: const ValueKey('attack-targeting-instruction'),
        style: AonwTextStyles.bodySmall.copyWith(
          color: AonwHudFrame.reservesMenu(context)
              ? AonwMapStyle.dangerText
              : AonwColorTokens.danger,
        ),
      ),
    ),
  );
}

extension _MapSelectionCombatModal on _MapSelectionOverlayState {
  Widget _withCombatPreview(Widget child) => CombatPreviewModalHost(
    key: ValueKey(controller.clientSessionIdentity?.instance ?? controller),
    state:
        interaction.attackTargeting?.unitId ==
            interaction.combat?.attackerUnitId
        ? interaction.combat
        : null,
    player: scene.player,
    map: scene.map,
    enabled: controller.canConfirmCombat,
    canCancel: controller.canCancelInteraction,
    onConfirm: controller.confirmCombat,
    onCancel: controller.cancelInteraction,
    onCityConquestAction: controller.setCityConquestAction,
    child: child,
  );
}
