part of 'map_selection_overlay.dart';

extension _MapSelectionAttackControls on _MapSelectionPanel {
  List<Widget> _attackActions(BuildContext context) {
    if (readOnly) return const [];
    final state = interaction.actionDeck;
    final attack = state?.loading == true ? null : state?.options?.attack;
    final rejection = attack?.rejectionCode;
    // Capability and current eligibility are separate native facts.
    if (attack?.supportsAttack == false) {
      return const [];
    }
    final label = context.aonwL10n.combatAttackAction;
    final tooltip = rejection == null
        ? label
        : '$label · ${combatFailureMessage(context.aonwL10n, CombatFailureView.rejected(rejection))}';
    final count = attack?.targets.length ?? 0;
    return [
      AonwToolbarButton(
        key: const ValueKey('unit-attack-targeting'),
        label: label,
        tooltip: tooltip,
        icon: AonwToolbarIconData.attack,
        color: AonwColorTokens.danger,
        prominent: onStartAttackTargeting != null && count > 0,
        disabledOpacity: 0.68,
        focusNode: attackFocusNode,
        badgeLabel: count > 0 ? '$count' : null,
        onPressed: _commandsEnabled ? onStartAttackTargeting : null,
      ),
    ];
  }
}

final class _AttackTargetingInstruction extends StatelessWidget {
  const _AttackTargetingInstruction({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: AonwSpacing.sm),
      child: Text(
        selected
            ? context.aonwL10n.combatAttackInstructionSelected
            : context.aonwL10n.combatAttackInstructionEmpty,
        key: const ValueKey('attack-targeting-instruction'),
        style: AonwTextStyles.bodySmall.copyWith(color: AonwColorTokens.danger),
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
