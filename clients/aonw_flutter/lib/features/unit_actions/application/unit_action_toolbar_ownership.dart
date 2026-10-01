import '../../map/application/map_interaction_state.dart';

bool unitActionToolbarDecisionActive(MapInteractionState interaction) => [
  interaction.route != null,
  interaction.attackTargeting != null,
  interaction.combat != null,
  interaction.city?.founderUnitId != null,
  interaction.worker?.actionsOpen == true,
  interaction.unitLogistics?.merchantSelection != null,
].contains(true);
