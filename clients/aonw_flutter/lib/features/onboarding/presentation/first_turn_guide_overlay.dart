import 'package:flutter/material.dart';

import '../../../design_system/widgets/aonw_hud_frame.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/application/game_session_state.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/map_presentation_controller.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../settings/presentation/client_settings_scope.dart';
import '../application/first_turn_guide_progress.dart';
import 'first_turn_guide_callout.dart';
import 'map_hint_menu.dart';

/// Explains controls using the current recipient's presentation state only.
final class FirstTurnGuideOverlay extends StatelessWidget {
  const FirstTurnGuideOverlay({
    required this.controller,
    this.blocked = false,
    super.key,
  });

  final MapPresentationController controller;
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final guide = controller.firstTurnGuide;
    final state = controller.state;
    if (guide == null || !guide.loaded || state is! GameSessionReady) {
      return const SizedBox.shrink();
    }
    if (_unavailable(state)) return const SizedBox.shrink();
    final actor = state.recipient.actorPlayerId;
    final progress = guide.progress(actor);
    void update(FirstTurnGuideProgress next) => guide.update(actor, next);
    final active =
        progress.status == FirstTurnGuideStatus.active &&
        (guide.hasProgress(actor) || _firstSelection(state));
    if (active) {
      return Positioned.fill(
        child: FirstTurnGuideCallout(progress: progress, onChanged: update),
      );
    }
    return _hints(
      context,
      state,
      guide.hasProgress(actor),
      () => update(progress.restore()),
    );
  }

  MapHintMode? _mode(GameSessionReady state) {
    final interaction = state.interaction;
    if (interaction.attackTargeting != null) {
      return interaction.combat?.preview == null
          ? MapHintMode.attack
          : MapHintMode.forecast;
    }
    return interaction.moveTargeting ? MapHintMode.movement : null;
  }

  Widget _hints(
    BuildContext context,
    GameSessionReady state,
    bool minimized,
    VoidCallback restore,
  ) {
    final actor = state.recipient.actorPlayerId;
    final settings = context
        .dependOnInheritedWidgetOfExactType<ClientSettingsScope>()
        ?.notifier;
    if (settings != null &&
        settings.isLoaded &&
        AonwHudFrame.reservesMenu(context)) {
      return MapHintMenu(
        key: ValueKey((controller.clientSessionIdentity?.instance, actor)),
        settings: settings,
        mode: _mode(state),
        tutorialMinimized: minimized,
        onTutorial: restore,
      );
    }
    final button = MapGamepadRegion(
      section: MapHudSection.globalActions,
      child: AonwHudIconButton(
        key: const ValueKey('restore-first-turn-guide'),
        tooltip: context.aonwL10n.firstTurnGuideText('restore'),
        icon: const Icon(Icons.help_outline),
        mapIcon: AonwToolbarIconData.help,
        onPressed: restore,
      ),
    );
    if (AonwHudFrame.verticalRail(context)) {
      return Positioned(
        top: AonwHudSideMenuLayout.top(context) + 62,
        left: AonwHudSideMenuLayout.left(context),
        child: button,
      );
    }
    return Positioned.fill(
      child: SafeArea(
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(padding: const EdgeInsets.all(12), child: button),
        ),
      ),
    );
  }

  bool _unavailable(GameSessionReady state) =>
      blocked ||
      controller.readOnly ||
      controller.networkConnection.blocksGameplay ||
      state.localAiTurn.blocksGameplay ||
      state.localHandoff.blocksGameplay ||
      state.turnAction.inFlight ||
      state.interaction.movementPending ||
      state.recipient.turnView.outcome.isTerminal;

  bool _firstSelection(GameSessionReady state) {
    if (state.recipient.turnView.number != 1) return false;
    final unitId = state.interaction.selectedUnitId;
    if (unitId != null && state.recipient.controlledUnitById(unitId) != null) {
      return true;
    }
    final cityId = state.interaction.city?.cityId;
    return cityId != null && state.recipient.controlledCityById(cityId) != null;
  }
}
