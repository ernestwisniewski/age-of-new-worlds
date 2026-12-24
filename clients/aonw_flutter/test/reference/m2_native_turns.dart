import 'package:aonw_flutter/app/navigation/aonw_router.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_notification_card.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/support/native_turn_automation_probe.dart';

/// Reproduce the default English menu roster with stable AI seeds. The
/// interactive wizard seeds each opponent from the time of the click.
Future<void> openHudMatch(
  NativeTurnAutomationProbe probe,
  LocalGameCatalogEntryView entry,
) async {
  await probe.openMenu();
  final context = probe.tester.element(
    find.byKey(const ValueKey('single-player')),
  );
  final navigator = Navigator.of(context);
  final setup = LocalMatchSetupView(
    assets: entry.assets,
    fogEnabled: true,
    paceProfile: LocalPaceProfileView.normal90,
    participants: [
      for (final (index, id) in entry.participantIds.indexed)
        _participant(context.aonwL10n, index, id),
    ],
  );
  bool? started;
  final opening = probe.controller
      .startLocalMatch(entry, setup)
      .then((ok) => started = ok);
  await probe.until(() => started != null, 'native match startup');
  expect(await opening, isTrue);
  navigator.pushNamed(AonwRoute.map.location);
  await probe.until(
    () =>
        find.byKey(const ValueKey('map-viewport')).evaluate().isNotEmpty &&
        probe.startingUnitFocused,
    'starting unit on ${entry.mapId}',
  );
  expect(probe.ready.scene.map.mapId, entry.mapId);
}

LocalParticipantSetupView _participant(
  AonwLocalizations l10n,
  int index,
  String id,
) {
  // The wizard starts with Japan. Larger maps append unused countries.
  const roster = [
    (LocalPlayerCountryView.poland, 0xff3d5a80),
    (LocalPlayerCountryView.japan, 0xffee6c4d),
    (LocalPlayerCountryView.ukraine, 0xff4f772d),
    (LocalPlayerCountryView.germany, 0xfff4d35e),
  ];
  final (country, color) = roster[index];
  return LocalParticipantSetupView(
    id: id,
    name: index == 0
        ? l10n.defaultPlayerName
        : l10n.defaultNumberedAiName(index + 1),
    colorValue: color,
    country: country,
    control: index == 0
        ? LocalPlayerControlView.human
        : LocalPlayerControlView.ai,
    ai: index == 0 ? null : LocalAiProfileView(seed: 41 + index),
  );
}

/// Advance a live single-player opening using the native command pipeline.
/// Call after opening the map and dismissing the guide, before freezing Flame.
Future<void> advanceToHudTurn(
  NativeTurnAutomationProbe probe,
  int targetTurn,
) async {
  expect(targetTurn, greaterThan(1));
  expect(targetTurn, greaterThanOrEqualTo(probe.ready.recipient.turn));
  if (probe.ready.recipient.turn == 1) await _startCapital(probe);
  while (probe.ready.recipient.turn < targetTurn) {
    final revision = probe.ready.recipient.stamp.revision;
    await _resolveTurn(probe);
    expect(probe.ready.recipient.stamp.revision, greaterThan(revision));
  }
  expect(probe.ready.recipient.turnView.outcome.isTerminal, isFalse);
  await _focusWarrior(probe);
  await _dismissNotices(probe);
  final view = probe.ready.recipient;
  expect(view.turn, targetTurn);
  expect(view.actorPlayerId, 'player-1');
  expect(
    view.cities.any(
      (c) => c.ownerPlayerId == view.actorPlayerId && c.isCapital,
    ),
    isTrue,
  );
  expect(view.turnView.canEndTurn, isTrue);
  expect(probe.count('foundCity'), 1);
  expect(probe.count('advanceAiTurn'), greaterThanOrEqualTo(targetTurn - 1));
  expect(probe.count('endTurn'), targetTurn - 1);
}

Future<void> _startCapital(NativeTurnAutomationProbe probe) async {
  if (probe.ready.interaction.selectedUnitId == 'player-1-warrior') {
    await probe.skipFirstUnit();
  }
  final controller = probe.controller;
  controller.openCityFounding();
  await probe.until(
    () => probe.ready.interaction.city?.foundingOptions != null,
    'opening founding options',
  );
  final options = probe.ready.interaction.city!.foundingOptions!;
  final needed =
      options.requiredControlledHexes - options.selectedControlledHexes.length;
  for (final hex in options.availableControlledHexes.take(needed)) {
    controller.toggleCityFoundingHex(hex);
    await probe.until(
      () => probe.ready.interaction.city!.foundingSelection.contains(hex),
      'capital territory $hex',
    );
  }
  controller.confirmCityFounding();
  await probe.until(() {
    final founder = probe.ready.recipient.controlledUnitById(
      options.founderUnitId,
    );
    return (founder?.cityFoundingRemainingTurns ?? 0) > 0;
  }, 'capital under construction');
}

Future<void> _resolveTurn(NativeTurnAutomationProbe probe) async {
  await probe.until(() {
    final state = probe.ready;
    return state.recipient.turnView.outcome.isTerminal ||
        !state.localAiTurn.blocksGameplay &&
            !state.turnAction.inFlight &&
            !state.research.loading &&
            !state.research.commandPending &&
            !state.turnAction.pendingWork.loading &&
            state.turnAction.pendingWork.view != null;
  }, 'turn choices');
  final before = probe.ready;
  final view = before.recipient;
  expect(view.turnView.outcome.isTerminal, isFalse);
  final actions = before.turnAction.pendingWork.view!.actions;
  // Choose only disclosed work. Keep the warrior in place while the native
  // turn pipeline resolves rival actions and production.
  if (actions.whereType<PendingResearchTurnActionView>().isNotEmpty) {
    final option = before.research.options!.options.firstWhere(
      (o) => o.availability == TechnologyAvailabilityView.available,
    );
    probe.controller.selectTechnology(option.technology);
    await probe.until(
      () =>
          probe.ready.recipient.research.activeTechnologyId ==
          option.technology.name,
      'start research',
    );
    return;
  }
  final city = actions
      .whereType<PendingCityProductionTurnActionView>()
      .firstOrNull;
  if (city != null) {
    await _produce(probe, city.cityId);
    return;
  }
  expect(view.turnView.canEndTurn, isTrue);
  probe.controller.endTurn();
  await probe.until(
    () =>
        probe.ready.recipient.turnView.outcome.isTerminal ||
        probe.ready.recipient.turn > view.turn &&
            !probe.ready.localAiTurn.blocksGameplay,
    'resolve human turn ${view.turn}',
  );
}

Future<void> _produce(NativeTurnAutomationProbe probe, String id) async {
  final before = probe.ready.recipient.stamp.revision;
  probe.controller.selectCity(id);
  await probe.until(
    () => probe.ready.interaction.production?.options?.cityId == id,
    'production options',
  );
  final options = probe.ready.interaction.production!.options!;
  final target = options.buildings
      .followedBy(options.projects)
      .firstWhere((o) => o.blocker == null)
      .target;
  final action = switch (target) {
    BuildingProductionTargetView(:final building) => StartBuildingActionView(
      cityId: id,
      building: building,
    ),
    ProjectProductionTargetView(:final project) => StartCityProjectActionView(
      cityId: id,
      project: project,
    ),
    _ => throw StateError('Expected building or project'),
  };
  probe.controller.executeProductionAction(action);
  await probe.until(
    () => probe.ready.recipient.stamp.revision > before,
    'begin production',
  );
}

Future<void> _focusWarrior(NativeTurnAutomationProbe probe) async {
  const id = 'player-1-warrior';
  probe.controller.selectUnit(id);
  await probe.until(
    () =>
        probe.ready.interaction.actionDeck?.options?.unitId == id &&
        probe.ready.interaction.reachable != null,
    'focus warrior',
  );
  if (!probe.ready.interaction.moveTargeting) {
    probe.controller.toggleMoveTargeting();
  }
  await probe.idle();
  expect(probe.ready.interaction.selectedUnitId, id);
  expect(probe.ready.interaction.moveTargeting, isTrue);
}

// Acknowledge local notices without accepting or rejecting an AI proposal.
Future<void> _dismissNotices(NativeTurnAutomationProbe probe) async {
  await probe.tester.pump(const Duration(seconds: 4));
  // A diplomatic decision can cover the activity cards below it.
  final dismiss = find
      .byKey(const ValueKey('dismiss-diplomacy-notice'))
      .hitTestable();
  for (var n = 0; n < 8 && dismiss.evaluate().isNotEmpty; n++) {
    await probe.tapTarget(dismiss);
  }
  final cards = find.byType(ActivityNotificationCard);
  for (var n = 0; n < 20 && cards.evaluate().isNotEmpty; n++) {
    final card = probe.tester.widget<ActivityNotificationCard>(cards.first);
    await probe.tap(
      ValueKey((
        'dismiss-activity-notification',
        card.notification.entry.sequence,
      )),
    );
  }
  expect(cards, findsNothing);
  await probe.pumpFrame();
  expect(
    find.byKey(const ValueKey('unit-move-targeting')).hitTestable(),
    findsOneWidget,
  );
}
