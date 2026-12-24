import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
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
    this.hintSlot,
    super.key,
  });

  final MapPresentationController controller;
  final bool blocked;
  final AonwHudSideAction? hintSlot;

  /// The selection dock owns the space for this hint. Seeing it never
  /// starts the tutorial or writes progress for the current player.
  static Widget? movementTip(MapPresentationController controller) {
    final guide = controller.firstTurnGuide;
    final state = controller.state;
    if (guide == null ||
        !guide.loaded ||
        state is! GameSessionReady ||
        state.recipient.turnView.number != 1 ||
        guide.hasProgress(state.recipient.actorPlayerId) ||
        _unavailable(controller, state) ||
        !_awaitingMoveTarget(state) ||
        !controller.canToggleMoveTargeting) {
      return null;
    }
    return const _MovementTip();
  }

  static bool _awaitingMoveTarget(GameSessionReady state) {
    final interaction = state.interaction;
    return state.inspection == null &&
        interaction.moveTargeting &&
        interaction.route == null &&
        interaction.movementError == null &&
        interaction.selectionCommandsReady &&
        !interaction.hasExclusiveOrder &&
        interaction.reachable?.canStartTargeting(state.recipient) == true;
  }

  @override
  Widget build(BuildContext context) {
    final guide = controller.firstTurnGuide;
    final state = controller.state;
    if (guide == null || !guide.loaded || state is! GameSessionReady) {
      return const SizedBox.shrink();
    }
    if (blocked || _unavailable(controller, state)) {
      return const SizedBox.shrink();
    }
    final actor = state.recipient.actorPlayerId;
    final progress = guide.progress(actor);
    void update(FirstTurnGuideProgress next) => guide.update(actor, next);
    if (guide.hasProgress(actor) &&
        progress.status == FirstTurnGuideStatus.active) {
      return Positioned.fill(
        child: FirstTurnGuideCallout(progress: progress, onChanged: update),
      );
    }
    return _hints(
      context,
      state,
      progress.status == FirstTurnGuideStatus.minimized,
      () => update(progress.restore()),
    );
  }

  Widget _hints(
    BuildContext context,
    GameSessionReady state,
    bool minimized,
    VoidCallback restore,
  ) {
    final actor = state.recipient.actorPlayerId;
    final settings = ClientSettingsScope.maybeControllerOf(context);
    if (settings != null && AonwHudFrame.of(context)?.hasHintMenu == true) {
      return MapHintMenu(
        key: ValueKey((controller.clientSessionIdentity?.instance, actor)),
        settings: settings,
        buttonSlot: hintSlot,
        mode: MapHintMode.forSession(state),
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
    return positionMapHintButton(context, button, hintSlot);
  }

  static bool _unavailable(
    MapPresentationController controller,
    GameSessionReady state,
  ) =>
      controller.readOnly ||
      controller.networkConnection.blocksGameplay ||
      state.localAiTurn.blocksGameplay ||
      state.localHandoff.blocksGameplay ||
      state.turnAction.inFlight ||
      state.interaction.movementPending ||
      state.recipient.turnView.outcome.isTerminal;
}

final class _MovementTip extends StatelessWidget {
  const _MovementTip();

  @override
  Widget build(BuildContext context) {
    // At large type sizes the selection dock can grow beyond half the map.
    // Keep the central unit clear and leave the instruction in Help.
    final height = MediaQuery.sizeOf(context).height;
    if (height < 540 ||
        (height < 720 && MediaQuery.textScalerOf(context).scale(14) >= 21)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      key: const ValueKey('first-turn-movement-tip'),
      child: Container(
        margin: const EdgeInsets.only(bottom: AonwSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AonwSpacing.md,
          vertical: AonwSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AonwColorTokens.background.withAlpha(225),
          borderRadius: BorderRadius.circular(AonwRadii.panel),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AonwToolbarIcon(
              AonwToolbarIconData.help,
              size: 18,
              color: AonwColorTokens.brand,
            ),
            const SizedBox(width: AonwSpacing.sm),
            Flexible(
              child: Text(
                context.aonwL10n.firstTurnMovementTip,
                style: AonwTextStyles.body.copyWith(
                  fontSize: 14,
                  color: AonwColorTokens.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
