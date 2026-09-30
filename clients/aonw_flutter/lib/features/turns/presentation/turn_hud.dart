import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../local_game/application/local_ai_turn_state.dart';
import '../../map/presentation/input/map_gamepad_navigation.dart';
import '../../map/presentation/widgets/map_bottom_dock.dart';
import '../../map/presentation/widgets/map_gamepad_region.dart';
import '../../map/read_model/player_map_view.dart';
import '../../onboarding/presentation/first_turn_guide_targets.dart';
import '../application/turn_action_state.dart';
import '../read_model/recipient_turn_view.dart';

part 'turn_command_deck.dart';
part 'turn_end_action.dart';
part 'turn_navigation_actions.dart';

final class TurnPresentationOverlays extends StatelessWidget {
  const TurnPresentationOverlays({
    required this.turn,
    required this.turnMode,
    required this.action,
    required this.onPrimaryAction,
    this.onNavigateTurn,
    this.selection,
    required this.localAiTurn,
    super.key,
  });

  final RecipientTurnView turn;
  final MatchTurnModeView turnMode;
  final TurnActionState action;
  final Future<void> Function() onPrimaryAction;
  final ValueChanged<int>? onNavigateTurn;
  final Widget? selection;
  final LocalAiTurnState localAiTurn;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: _TurnCommandDeck(
          turn: turn,
          turnMode: turnMode,
          action: action,
          localAiTurn: localAiTurn,
          onPrimaryAction: onPrimaryAction,
          onNavigateTurn: onNavigateTurn,
          selection: selection,
        ),
      ),
    ],
  );
}

final class _TurnFailure extends StatelessWidget {
  const _TurnFailure({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

String _turnStatus(AonwLocalizations l10n, RecipientTurnView turn) {
  if (turn.outcome.isTerminal) {
    return l10n.turnText('outcome${_titleCase(turn.outcome.condition.name)}');
  }
  final status = turn.pendingAction != null
      ? 'pendingAction'
      : turn.ownSubmitted
      ? 'submitted'
      : turn.ownState?.name ?? 'waiting';
  return l10n.turnText('status${_titleCase(status)}');
}

String? _turnFailure(AonwLocalizations l10n, TurnActionFailureView? failure) {
  if (failure == null) return null;
  final code = failure.rejectionCode?.wireCode ?? failure.code?.name ?? 'other';
  return l10n.turnFailure(code);
}

String _titleCase(String value) =>
    '${value.substring(0, 1).toUpperCase()}${value.substring(1)}';
