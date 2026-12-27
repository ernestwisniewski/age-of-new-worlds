import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart';

import 'native_turn_automation_probe.dart';

extension NativeWindowAutomationProbe on NativeTurnAutomationProbe {
  Future<void> pauseAiAndResume() async {
    final game = tester
        .widget<FlameMapViewport>(find.byType(FlameMapViewport))
        .game;
    // On the starter map the AI guards the settler on turn one, then
    // moves into the new capital on turn two. Observe that actual move.
    await selectResearchAndEndTurn();
    await setAutomaticEnds(false);
    await skipStartingUnits();
    await _requireFocusedWindow();
    await setAutomaticEnds(true);
    await until(
      () => ready.localAiTurn.inFlight && game.hasActiveUnitEffects,
      'AI movement before minimizing the native window',
    );
    await windowManager.minimize();
    final timer = Stopwatch()..start();
    while (game.debugViewportActive) {
      if (timer.elapsed > const Duration(seconds: 5)) {
        fail(
          'Minimized native window did not suspend the viewport: '
          '${await _windowState()}',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(tester.binding.lifecycleState, isNot(AppLifecycleState.resumed));
    expect(game.paused, isTrue);
    expect(ready.localAiTurn.inFlight, isTrue);
    final revision = ready.recipient.stamp.revision;
    final completed = game.world.effectHost.debugCompletedMovementCount;
    final positions = {
      for (final unit in ready.recipient.units)
        if (game.world.unitLayer.componentForUnit(unit.id) case final sprite?)
          unit.id: sprite.visualCenter,
    };
    final commands = requests.length;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(ready.recipient.stamp.revision, revision);
    expect(game.world.effectHost.debugCompletedMovementCount, completed);
    for (final entry in positions.entries) {
      expect(
        game.world.unitLayer.componentForUnit(entry.key)?.visualCenter,
        entry.value,
      );
    }
    expect(requests.length, commands);
    final restorations = foregroundRestorations;
    await pumpFrame();
    await nextHumanTurn(3);
    expect(tester.binding.lifecycleState, AppLifecycleState.resumed);
    expect(game.debugViewportActive, isTrue);
    expect(foregroundRestorations, greaterThan(restorations));
    expect(count('skipUnitTurn'), 4);
    expect(count('endTurn'), 2);
    expect(count('advanceAiTurn'), 2);
    await idle();
  }
}

Future<String> _windowState() async =>
    'Native pause window: minimized=${await windowManager.isMinimized()}, '
    'fullscreen=${await windowManager.isFullScreen()}, '
    'visible=${await windowManager.isVisible()}, '
    'focused=${await windowManager.isFocused()}, '
    'lifecycle=${WidgetsBinding.instance.lifecycleState}';

Future<void> _requireFocusedWindow() async {
  final timer = Stopwatch()..start();
  while (!await windowManager.isFocused()) {
    if (timer.elapsed > const Duration(seconds: 5)) {
      fail(
        'Window pause probe requires an unlocked desktop and a focused window: '
        '${await _windowState()}',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
