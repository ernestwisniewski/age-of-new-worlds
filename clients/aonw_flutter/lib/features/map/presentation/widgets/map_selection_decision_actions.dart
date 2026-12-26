part of 'map_selection_overlay.dart';

enum _SelectionDecision { founding, worker, combat, attack, movement }

({Widget? confirmation, Widget? cancel})? _selectionActions(
  MapInteractionState interaction,
  MapPresentationController controller,
) {
  if (controller.readOnly || interaction.city?.managementMode != null) {
    return null;
  }
  final decision = _selectionDecision(interaction);
  if (decision == null) return null;
  return (
    confirmation: _selectionConfirmation(decision, interaction, controller),
    cancel: decision == _SelectionDecision.founding
        ? null
        : Builder(
            builder: (context) =>
                _selectionCancel(context, interaction, controller),
          ),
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
) => AonwToolbarButton(
  key: interaction.attackTargeting != null
      ? const ValueKey('cancel-attack-targeting')
      : const ValueKey('cancel-map-decision'),
  tooltip: interaction.attackTargeting != null
      ? context.aonwL10n.combatCancelAttack
      : MaterialLocalizations.of(context).cancelButtonLabel,
  icon: AonwToolbarIconData.close,
  danger: interaction.attackTargeting != null,
  selected: interaction.attackTargeting != null,
  showLabel: interaction.attackTargeting != null,
  onPressed: controller.canCancelInteraction
      ? controller.cancelInteraction
      : null,
);

Widget? _selectionConfirmation(
  _SelectionDecision decision,
  MapInteractionState interaction,
  MapPresentationController controller,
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
  );
}

/// The existing feature controls own their availability and command payloads.
/// This compositor only places the current decision outside the detail scroll.
final class _SelectionDecisionActions extends StatelessWidget {
  const _SelectionDecisionActions({
    required this.decision,
    required this.interaction,
    required this.controller,
    super.key,
  });

  final _SelectionDecision decision;
  final MapInteractionState interaction;
  final MapPresentationController controller;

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
        onAction: controller.executeWorkerAction,
      ),
      _SelectionDecision.combat => CombatConfirmation(
        state: interaction.combat!,
        enabled: controller.canConfirmCombat,
        onConfirm: controller.confirmCombat,
      ),
      _SelectionDecision.movement =>
        interaction.route == null
            ? const SizedBox.shrink()
            : AonwButton(
                key: const ValueKey('confirm-move'),
                onPressed: enabled ? controller.confirmMove : null,
                icon: const Icon(Icons.directions_walk),
                label: context.aonwL10n.confirmMove,
              ),
    };
  }
}
