import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'native_turn_automation_probe.dart';

Future<void> startFoundingFromMenu(
  WidgetTester tester,
  LocalGameCatalogEntryView entry,
) async {
  final probe = NativeTurnAutomationProbe(tester);
  try {
    await openPackagedMap(probe, entry);
    if (probe.ready.interaction.selectedUnitId == 'player-1-warrior') {
      await probe.skipFirstUnit();
    }
    expect(probe.ready.interaction.selectedUnitId, 'player-1-settler');
    await _startFounding(probe);
    await probe.idle();
  } finally {
    await probe.close();
  }
}

Future<void> openPackagedMap(
  NativeTurnAutomationProbe probe,
  LocalGameCatalogEntryView entry,
) async {
  await probe.openMenu();
  await probe.tap(const ValueKey('single-player'));
  if (entry.id != LocalGameScenarioView.starterDuel) {
    await probe.tap(
      const ValueKey(('scenario', LocalGameScenarioView.starterDuel)),
    );
    final item = find.byWidgetPredicate(
      (widget) =>
          widget is DropdownMenuItem<LocalGameCatalogEntryView> &&
          widget.value == entry,
    );
    await probe.tapTarget(
      find.descendant(of: item.last, matching: find.byType(Text)),
    );
    final selected = find.byKey(ValueKey(('scenario', entry.id)));
    await probe.until(
      () => selected.evaluate().isNotEmpty,
      'selected ${entry.mapId}',
    );
  }
  await probe.tap(const ValueKey('continue-to-summary'));
  await probe.tap(const ValueKey('start-game'));
  await probe.until(
    () =>
        find.byKey(const ValueKey('map-viewport')).evaluate().isNotEmpty &&
        probe.startingUnitFocused,
    'starting unit on ${entry.mapId}',
  );
  expect(probe.ready.scene.map.mapId, entry.mapId);
}

Future<void> _startFounding(NativeTurnAutomationProbe probe) async {
  await probe.tap(const ValueKey('open-city-founding'));
  await probe.until(
    () => probe.ready.interaction.city?.foundingOptions != null,
    'native founding options',
  );
  final options = probe.ready.interaction.city!.foundingOptions!;
  expect(options.founderUnitId, 'player-1-settler');
  final needed =
      options.requiredControlledHexes - options.selectedControlledHexes.length;
  if (needed > 0) await probe.tap(const ValueKey('toggle-founding-tiles'));
  for (final hex in options.availableControlledHexes.take(needed)) {
    await probe.tap(ValueKey(('founding-tile', hex)));
    await probe.until(
      () => probe.ready.interaction.city!.foundingSelection.contains(hex),
      'selected founding hex $hex',
    );
  }
  await probe.tap(const ValueKey('confirm-city-founding'));
  final founder = options.founderUnitId;
  await probe.until(() {
    final unit = probe.ready.recipient.controlledUnitById(founder);
    return (unit?.cityFoundingRemainingTurns ?? 0) > 0;
  }, 'first city under construction');
  expect(probe.count('foundCity'), 1);
  expect(probe.count('endTurn'), 0);
}
