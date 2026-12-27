import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter/material.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

const turnActionTestTargets = <PendingTurnActionView>[
  PendingUnitTurnActionView(
    unitId: 'preview-commander',
    coordinate: (col: 0, row: 0),
  ),
  PendingCityProductionTurnActionView(
    cityId: 'preview-city',
    coordinate: (col: 1, row: 1),
  ),
  PendingResearchTurnActionView(),
];

Widget turnActionButtonTestApp({
  required VoidCallback onPrimary,
  required ValueChanged<PendingTurnActionView> onSelect,
  Size size = const Size(800, 600),
  Locale locale = const Locale('en'),
  double scale = 1,
  bool canActivate = true,
  int currentActionIndex = 1,
  RecipientTurnView? turn,
  TurnActionState action = const TurnActionState(),
  bool workLoading = false,
  bool hasPrimaryManualDecision = false,
  String? primaryManualDecisionTooltip,
  List<PendingTurnActionView> targets = turnActionTestTargets,
  MatchTurnModeView turnMode = MatchTurnModeView.sequential,
  Widget? selection,
  Widget Function(Widget child)? commandWrapper,
}) {
  final recipient = PlayerMapView.preview(
    actorPlayerId: 'preview-player',
    stamp: testSessionStamp(),
    turn: 8,
    pendingAction: null,
    units: [testVisibleUnit()],
    cities: [testCityView()],
  );
  return RepaintBoundary(
    key: const ValueKey('turn-action-golden'),
    child: LocalizedTestApp(
      debugShowCheckedModeBanner: false,
      theme: AonwTheme.dark,
      locale: locale,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: _wrappedCommand(
            commandWrapper,
            TurnPresentationOverlays(
              selection: selection,
              turn:
                  turn ??
                  RecipientTurnView(
                    canEndTurn: true,
                    number: 8,
                    ownState: RecipientTurnStateView.active,
                    ownSubmitted: false,
                    requiredSubmissionCount: 1,
                    submittedCount: 0,
                    pendingAction: null,
                    outcome: recipient.turnView.outcome,
                  ),
              turnMode: turnMode,
              action: action,
              workLoading: workLoading,
              hasPrimaryManualDecision: hasPrimaryManualDecision,
              primaryManualDecisionTooltip: primaryManualDecisionTooltip,
              onPrimaryAction: () async => onPrimary(),
              localAiTurn: const LocalAiTurnState.idle(),
              pendingWork: PendingTurnActionsView(
                stamp: recipient.stamp,
                actorPlayerId: recipient.actorPlayerId,
                canActivate: canActivate,
                actions: targets,
              ),
              recipient: recipient,
              currentActionIndex: currentActionIndex,
              onSelectTurnAction: onSelect,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _wrappedCommand(Widget Function(Widget)? wrapper, Widget command) =>
    wrapper?.call(command) ?? command;
