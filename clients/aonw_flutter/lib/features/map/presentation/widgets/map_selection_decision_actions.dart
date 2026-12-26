part of 'map_selection_overlay.dart';

enum _SelectionDecision { founding, worker, combat, attack, movement }

({Widget? confirmation, Widget? cancel})? _selectionActions(
  BuildContext context,
  MapInteractionState interaction,
  MapPresentationController controller,
) {
  if (controller.readOnly || interaction.city?.managementMode != null) {
    return null;
  }
  final decision = _selectionDecision(interaction);
  if (decision == null) return null;
  final cancel = decision == _SelectionDecision.founding
      ? null
      : _selectionCancel(context, interaction, controller);
  final mapCancel = AonwHudFrame.reservesMenu(context) ? cancel : null;
  final confirmation = _selectionConfirmation(
    decision,
    interaction,
    controller,
    mapCancel,
  );
  // Targeting without a preview still needs its own exit in the toolbar.
  return (
    confirmation: confirmation,
    cancel: confirmation == null || mapCancel == null ? cancel : null,
  );
}

_SelectionDecision? _selectionDecision(MapInteractionState interaction) =>
    switch (interaction) {
      MapInteractionState(city: CityState(founderUnitId: _?)) =>
        _SelectionDecision.founding,
      MapInteractionState(worker: WorkerState(actionsOpen: true)) =>
        _SelectionDecision.worker,
      MapInteractionState(combat: CombatState(lastExecution: null)) =>
        _SelectionDecision.combat,
      MapInteractionState(attackTargeting: _?) => _SelectionDecision.attack,
      MapInteractionState(route: _?) => _SelectionDecision.movement,
      MapInteractionState(moveTargeting: true) => _SelectionDecision.movement,
      _ => null,
    };

Widget _selectionCancel(
  BuildContext context,
  MapInteractionState interaction,
  MapPresentationController controller,
) {
  final attack = interaction.attackTargeting != null;
  final key = attack
      ? const ValueKey('cancel-attack-targeting')
      : const ValueKey('cancel-map-decision');
  final cancel = controller.canCancelInteraction
      ? controller.cancelInteraction
      : null;
  if (AonwHudFrame.reservesMenu(context)) {
    return AonwMapDecision.cancelButton(
      key: key,
      label: attack
          ? context.aonwL10n.combatCancelAttack
          : context.aonwL10n.cancelDialog,
      onPressed: cancel,
    );
  }
  return AonwToolbarButton(
    key: key,
    tooltip: attack
        ? context.aonwL10n.combatCancelAttack
        : MaterialLocalizations.of(context).cancelButtonLabel,
    icon: AonwToolbarIconData.close,
    danger: attack,
    selected: attack,
    showLabel: attack,
    onPressed: cancel,
  );
}

Widget? _selectionConfirmation(
  _SelectionDecision decision,
  MapInteractionState interaction,
  MapPresentationController controller,
  Widget? mapCancel,
) {
  if (decision == _SelectionDecision.movement && interaction.route == null) {
    return null;
  }
  if (decision == _SelectionDecision.attack) return null;
  if (decision == _SelectionDecision.combat &&
      interaction.attackTargeting != null) {
    return null;
  }
  return _SelectionDecisionActions(
    key: ValueKey((decision, interaction.worker?.previewedImprovement)),
    decision: decision,
    interaction: interaction,
    controller: controller,
    mapCancel: mapCancel,
  );
}

/// The existing feature controls own their availability and command payloads.
/// This compositor only places the current decision outside the detail scroll.
final class _SelectionDecisionActions extends StatelessWidget {
  const _SelectionDecisionActions({
    required this.decision,
    required this.interaction,
    required this.controller,
    required this.mapCancel,
    super.key,
  });

  final _SelectionDecision decision;
  final MapInteractionState interaction;
  final MapPresentationController controller;
  final Widget? mapCancel;

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const ValueKey('map-selection-actions'),
    width: double.infinity,
    child: _confirm(context),
  );

  Widget _confirm(BuildContext context) {
    final enabled = controller.canCancelInteraction;
    return switch (decision) {
      _SelectionDecision.attack => const SizedBox.shrink(),
      _SelectionDecision.founding => CityFoundingConfirmation(
        state: interaction.city!,
        enabled: enabled,
        onConfirm: () => controller.confirmCityFounding(interaction.city!),
        onCancel: () => controller.cancelCityFounding(interaction.city!),
      ),
      _SelectionDecision.worker => WorkerImprovementConfirmation(
        state: interaction.worker!,
        enabled: enabled,
        mapCancel: mapCancel,
        onAction: controller.executeWorkerAction,
      ),
      _SelectionDecision.combat => CombatConfirmation(
        state: interaction.combat!,
        enabled: controller.canConfirmCombat,
        mapCancel: mapCancel,
        onConfirm: controller.confirmCombat,
      ),
      _SelectionDecision.movement => _move(context, controller.canConfirmMove),
    };
  }

  Widget _move(BuildContext context, bool enabled) {
    if (interaction.route == null) return const SizedBox.shrink();
    const key = ValueKey('confirm-move');
    final label = context.aonwL10n.confirmMove;
    final confirm = enabled ? controller.confirmMove : null;
    final cancel = mapCancel;
    if (cancel == null) {
      return AonwButton(
        key: key,
        onPressed: confirm,
        icon: const Icon(Icons.directions_walk),
        label: label,
      );
    }
    return AonwMapDecision(
      cancel: cancel,
      confirm: AonwMapDecision.confirmButton(
        key: key,
        label: label,
        onPressed: confirm,
      ),
    );
  }
}
