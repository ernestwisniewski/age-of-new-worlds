import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../design_system/aonw_tokens.dart';
import '../../../../design_system/assets/sprite_frame_id.dart';
import '../../../../design_system/widgets/aonw_button.dart';
import '../../../../design_system/widgets/aonw_details_header.dart';
import '../../../../design_system/widgets/aonw_dialog_header.dart';
import '../../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../../design_system/widgets/aonw_map_decision.dart';
import '../../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../../design_system/widgets/aonw_stat_chip.dart';
import '../../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../../game/map/map_sprite_catalog.dart';
import '../../../../l10n/l10n.dart';
import '../../../army/presentation/army_detail_panel.dart';
import '../../../artifacts/presentation/artifact_details.dart';
import '../../../artifacts/presentation/artifact_panel.dart';
import '../../../artifacts/read_model/artifact_view.dart';
import '../../../audio/presentation/game_audio_actions.dart';
import '../../../cities/application/city_state.dart';
import '../../../cities/presentation/city_copy.dart';
import '../../../cities/presentation/city_founding_confirmation.dart';
import '../../../cities/presentation/city_panel.dart';
import '../../../cities/presentation/city_selection_panel.dart';
import '../../../cities/presentation/city_turn_overview.dart';
import '../../../cities/read_model/city_view.dart';
import '../../../combat/application/combat_state.dart';
import '../../../combat/presentation/combat_confirmation.dart';
import '../../../combat/presentation/combat_failure_messages.dart';
import '../../../combat/presentation/combat_panel.dart';
import '../../../combat/presentation/combat_preview_modal_host.dart';
import '../../../combat/read_model/combat_view.dart';
import '../../../logistics/application/unit_logistics_options_freshness.dart';
import '../../../logistics/application/unit_logistics_state.dart';
import '../../../logistics/presentation/merchant_destination_picker.dart';
import '../../../logistics/presentation/merchant_toolbar_actions.dart';
import '../../../logistics/read_model/unit_logistics_view.dart';
import '../../../onboarding/presentation/first_turn_guide_overlay.dart';
import '../../../onboarding/presentation/first_turn_guide_targets.dart';
import '../../../production/presentation/production_copy.dart';
import '../../../production/read_model/production_view.dart';
import '../../../unit_actions/application/unit_action_intent.dart';
import '../../../unit_actions/presentation/unit_action_deck.dart';
import '../../../unit_actions/read_model/unit_action_options_view.dart';
import '../../../unit_actions/read_model/unit_action_view.dart';
import '../../../workers/application/worker_state.dart';
import '../../../workers/presentation/worker_improvement_confirmation.dart';
import '../../../workers/presentation/worker_panel.dart';
import '../../../workers/read_model/worker_view.dart';
import '../../application/game_session_state.dart';
import '../../application/map_interaction_state.dart';
import '../../read_model/map_scene.dart';
import '../../read_model/map_view.dart';
import '../../read_model/pending_action_view.dart';
import '../../read_model/player_map_view.dart';
import '../input/map_gamepad_navigation.dart';
import '../location_direction.dart';
import '../map_palette.dart';
import '../map_presentation_controller.dart';
import '../map_render_snapshot.dart';
import '../map_supply.dart';
import '../map_target_feedback.dart';
import '../route_withdrawal_risk.dart';
import '../withdrawal_options.dart';
import '../withdrawal_route_ranking.dart';
import 'map_bottom_dock.dart';
import 'map_failure_messages.dart';
import 'map_gamepad_region.dart';
import 'map_selection_action_strip.dart';
import 'map_selection_section.dart';
import 'map_supply_controls.dart';

part 'map_selection_city.dart';
part 'map_selection_decision_actions.dart';
part 'map_selection_feature_controls.dart';
part 'map_selection_movement_controls.dart';
part 'map_selection_withdrawal.dart';
part 'map_selection_withdrawal_route.dart';
part 'map_selection_order_status.dart';
part 'map_selection_toolbar.dart';
part 'map_selection_unit_details.dart';
part 'map_unit_details.dart';
part 'map_unit_supply_recovery.dart';
part 'map_selection_feedback.dart';
part 'map_selection_attack_controls.dart';
part 'map_selection_attack_focus.dart';
part 'map_selection_army_detail.dart';
part 'map_selection_compact_army.dart';
part 'map_selection_merchant.dart';
part 'map_selection_merchant_focus.dart';
part 'map_selection_panel.dart';
part 'map_selection_overlay_state.dart';
part 'map_selection_road_action.dart';

final class MapSelectionOverlay extends StatefulWidget {
  const MapSelectionOverlay({
    required this.scene,
    required this.interaction,
    required this.controller,
    this.withdrawalFocus,
    this.onFocusWithdrawal,
    super.key,
  });

  final MapScene scene;
  final MapInteractionState interaction;
  final MapPresentationController controller;
  final FocusNode? withdrawalFocus;
  final void Function(MapHexCoordinate, bool)? onFocusWithdrawal;

  @override
  State<MapSelectionOverlay> createState() => _MapSelectionOverlayState();
}
