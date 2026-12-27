import 'dart:convert';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/app/navigation/aonw_app.dart';
import 'package:aonw_flutter/app/navigation/aonw_router.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/flame_map_viewport.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/application/client_settings_store.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart';

final class NativeTurnAutomationProbe {
  NativeTurnAutomationProbe(
    this.tester, {
    FirstTurnGuideStore? guideStore,
    ClientSettings? initialSettings,
  }) : settings = ClientSettingsController(
         store: _SettingsStore(initialSettings),
       ) {
    gateway = EngineGameSessionGateway(
      assets: rootBundle,
      sessionFactory: () async {
        final native = await createAonwEngineSession();
        expect(native, isNotNull);
        return _RecordedSession(native!, requests);
      },
    );
    controller = MapPresentationController(
      capabilities: gateway.capabilities,
      guideStore: guideStore,
    );
  }

  final WidgetTester tester;
  final requests = <Map<String, Object?>>[];
  final ClientSettingsController settings;
  late final EngineGameSessionGateway gateway;
  late final MapPresentationController controller;
  Size? _windowSize;
  var foregroundRestorations = 0;
  String? technology;
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> openMenu() async {
    expect(aonwEngineClientAvailable, isTrue);
    if (tester.binding is LiveTestWidgetsFlutterBinding) {
      await windowManager.ensureInitialized();
      _windowSize = await windowManager.getSize();
      await windowManager.setSize(const Size(1280, 900));
      await windowManager.show();
      await windowManager.focus();
    }
    await tester.pumpWidget(
      AonwApp(
        mapController: controller,
        settingsController: settings,
        locale: const Locale('en'),
      ),
    );
    await until(() => settings.isLoaded, 'settings loaded');
  }

  Future<void> start(
    LocalTurnModeView mode, {
    LocalPlayerControlView opponent = LocalPlayerControlView.ai,
  }) async {
    await openMenu();
    final entry = LocalGameCatalog.entries.first;
    expect(
      await controller.startLocalMatch(entry, _setup(mode, opponent)),
      isTrue,
    );
    Navigator.of(
      tester.element(find.byKey(const ValueKey('single-player'))),
    ).pushNamed(AonwRoute.map.location);
    await until(() => startingUnitFocused, 'automatic unit focus');
    expect(ready.recipient.actorPlayerId, 'player-1');
    expect(ready.recipient.turnView.number, 1);
    expect(ready.recipient.turnMode.name, mode.name);
    expect(count('endTurn'), 0);
    await idle();
  }

  bool get startingUnitFocused {
    final actor = ready.recipient.actorPlayerId;
    final unit = ready.interaction.selectedUnitId;
    final deck = ready.interaction.actionDeck;
    return (unit == '$actor-warrior' || unit == '$actor-settler') &&
        deck?.unitId == unit &&
        deck?.options != null;
  }

  Future<void> skipAndDismissResearch() async {
    await skipStartingUnits();
    await until(
      () => ready.interaction.researchFocused,
      'research focus after unit skip',
    );
    expect(count('skipUnitTurn'), 2);
    expect(count('endTurn'), 0);
    await tap(const ValueKey('close-research'));
    await until(() => !ready.interaction.researchFocused, 'research dismissal');
    await idle();
    expect(find.byKey(const ValueKey('close-research')), findsNothing);
    expect(count('selectTechnology'), 0);
    expect(count('endTurn'), 0);
  }

  Future<void> selectResearchAndEndTurn() async {
    await selectResearch();
    await setAutomaticEnds(true);
    await nextHumanTurn(2);
    expect(count('endTurn'), 1);
    expect(count('advanceAiTurn'), 1);
    expect(count('selectTechnology'), 1);
    await idle();
  }

  Future<void> selectResearch({bool dismissAfterSelection = true}) async {
    if (find.byKey(const ValueKey('close-research')).evaluate().isEmpty) {
      await tap(const ValueKey('open-research'));
    }
    final catalog = find.byKey(const ValueKey('research-options'));
    final recommendations = find.byKey(
      const ValueKey('research-recommendations'),
    );
    await until(
      () =>
          _currentResearchOptions &&
          (catalog.evaluate().isNotEmpty ||
              recommendations.evaluate().isNotEmpty),
      'current recipient research options rendered',
    );
    if (catalog.evaluate().isEmpty) {
      await tap(const ValueKey('research-recommendations-mode'));
    }
    final scrollable = find.descendant(
      of: catalog,
      matching: find.byType(Scrollable),
    );
    // Native benchmarkLive frames may trail the model and the mode toggle.
    // Wait for the actual catalog viewport before asking Flutter to scroll it.
    await until(
      () => _currentResearchOptions && scrollable.evaluate().length == 1,
      'current recipient research catalog viewport',
    );
    expect(catalog, findsOneWidget);
    expect(scrollable, findsOneWidget);
    expect(ready.research.failure, isNull);
    technology = ready.research.options!.options
        .firstWhere(
          (option) =>
              option.availability == TechnologyAvailabilityView.available,
        )
        .technology
        .name;
    await tester.scrollUntilVisible(
      find.byKey(ValueKey(('select-technology', technology!))),
      300,
      scrollable: scrollable,
    );
    await tap(ValueKey(('select-technology', technology!)));
    await until(
      () =>
          ready.recipient.research.activeTechnologyId == technology ||
          (!dismissAfterSelection && ready.localHandoff.blocksGameplay),
      'native research selection',
    );
    if (dismissAfterSelection &&
        find.byKey(const ValueKey('close-research')).evaluate().isNotEmpty) {
      await tap(const ValueKey('close-research'));
    }
  }

  bool get _currentResearchOptions {
    final state = ready;
    final options = state.research.options;
    final stamp = state.recipient.stamp;
    return options != null &&
        !state.research.loading &&
        !state.research.commandPending &&
        options.playerId == state.recipient.actorPlayerId &&
        options.stamp.revision == stamp.revision &&
        options.stamp.stateDigest == stamp.stateDigest &&
        options.stamp.mapHash == stamp.mapHash &&
        options.stamp.rulesetHash == stamp.rulesetHash;
  }

  Future<void> setAutomaticEnds(bool enabled) => settings.update(
    settings.settings.copyWith(
      automation: settings.settings.automation.copyWith(endTurn: enabled),
    ),
  );

  Future<void> skipNextTurn() async {
    await skipStartingUnits();
    await nextHumanTurn(3);
    expect(count('skipUnitTurn'), 4);
    expect(count('endTurn'), 2);
    expect(count('advanceAiTurn'), 2);
    await idle();
  }

  Future<void> nextHumanTurn(int turn) => until(
    () =>
        ready.recipient.turnView.number == turn &&
        !ready.turnAction.inFlight &&
        !ready.localAiTurn.blocksGameplay &&
        ready.recipient.actorPlayerId == 'player-1' &&
        startingUnitFocused,
    'human turn $turn after automatic ending and AI',
  );

  Future<void> tap(Key key) => tapTarget(find.byKey(key));

  Future<void> tapTarget(Finder target) async {
    await until(() => target.evaluate().isNotEmpty, 'visible $target');
    await tester.ensureVisible(target);
    await until(
      () => target.hitTestable().evaluate().isNotEmpty,
      'interactive $target',
    );
    await tester.tap(target);
    await pumpFrame();
  }

  Future<void> pumpFrame() async {
    final lifecycle = tester.binding.lifecycleState;
    if (tester.binding is AutomatedTestWidgetsFlutterBinding) {
      // Let the real engine isolate and texture decoder finish between frames.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 8)),
      );
    } else if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      await _restoreForeground();
    }
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> _restoreForeground() async {
    foregroundRestorations++;
    debugPrint('Restoring native test window: ${_diagnostics()}');
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
    debugPrint(
      'Native window restored: focused=${await windowManager.isFocused()}, '
      'visible=${await windowManager.isVisible()}',
    );
  }

  Future<void> until(bool Function() complete, String stage) async {
    final timer = Stopwatch()..start();
    do {
      await pumpFrame();
      expect(tester.takeException(), isNull, reason: stage);
      if (controller.state case GameSessionReady(
        :final turnAction,
        :final localAiTurn,
      )) {
        expect(turnAction.failure, isNull, reason: stage);
        expect(localAiTurn.failure, isNull, reason: stage);
      }
      if (timer.elapsed > const Duration(seconds: 45)) {
        fail('$stage timed out; state: ${_diagnostics()}; requests: $requests');
      }
    } while (!complete());
  }

  Map<String, Object?> _diagnostics() {
    final viewport = find.byType(FlameMapViewport);
    final game = viewport.evaluate().isEmpty
        ? null
        : tester.widget<FlameMapViewport>(viewport).game;
    return {
      'lifecycle': tester.binding.lifecycleState?.name,
      'viewportActive': game?.debugViewportActive,
      'paused': game?.paused,
      'effects': game?.hasActiveUnitEffects,
      if (controller.state case final GameSessionReady state) ...{
        'actor': state.recipient.actorPlayerId,
        'turn': state.recipient.turnView.number,
        'revision': state.recipient.stamp.revision,
        'selectedUnit': state.interaction.selectedUnitId,
        'turnCommand': state.turnAction.inFlight,
        'ai': state.localAiTurn.phase.name,
        'handoff': state.localHandoff.phase.name,
      },
    };
  }

  Future<void> idle() async {
    for (var frame = 0; frame < 10; frame++) {
      await pumpFrame();
    }
    final before = requests.length;
    for (var frame = 0; frame < 30; frame++) {
      await pumpFrame();
    }
    expect(
      requests.length,
      before,
      reason: 'idle map must not poll or repeat commands',
    );
  }

  int count(String type) =>
      requests.where((request) => request['type'] == type).length;

  Map<String, Object?> report(LocalTurnModeView mode) => {
    'turnMode': mode.name,
    'finalTurn': ready.recipient.turnView.number,
    'finalRevision': ready.recipient.stamp.revision,
    'technology': technology,
    'unitSkips': count('skipUnitTurn'),
    'automaticEnds': count('endTurn'),
    'aiTurns': count('advanceAiTurn'),
    'foregroundRestorations': foregroundRestorations,
    'requests': requests,
  };

  Future<void> close() async {
    await pumpFrame();
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrame();
    if (tester.binding is AutomatedTestWidgetsFlutterBinding) {
      await tester.runAsync(gateway.close);
    } else {
      await gateway.close();
    }
    if (_windowSize case final original?) await windowManager.setSize(original);
  }
}

extension NativeStartingOrders on NativeTurnAutomationProbe {
  Future<void> _skipSelectedUnit() async {
    final skip = find.byKey(const ValueKey(('unit-action', 'skip')));
    final more = find.byKey(const ValueKey('more-unit-actions'));
    await until(
      () =>
          skip.evaluate().isNotEmpty ||
          more.hitTestable().evaluate().isNotEmpty,
      'skip order or collapsed settler actions',
    );
    if (skip.evaluate().isEmpty) await tapTarget(more);
    await tapTarget(skip);
  }

  Future<void> skipFirstUnit() async {
    expect(startingUnitFocused, isTrue);
    final first = ready.interaction.selectedUnitId;
    await _skipSelectedUnit();
    await until(
      () => startingUnitFocused && ready.interaction.selectedUnitId != first,
      'actions for the other starting unit after skipping $first',
    );
    expect(ready.interaction.researchFocused, isFalse);
  }

  Future<void> skipStartingUnits() async {
    await skipFirstUnit();
    await _skipSelectedUnit();
  }
}

final class _RecordedSession implements AonwEngineSession {
  _RecordedSession(this.delegate, this.requests);
  final AonwEngineSession delegate;
  final List<Map<String, Object?>> requests;

  @override
  Future<String> requestJson(String request) {
    final envelope = jsonDecode(request) as Map<String, dynamic>;
    final body = envelope['request'] as Map<String, dynamic>;
    final action =
        (body['command'] ?? body['query'] ?? body) as Map<String, dynamic>;
    requests.add({
      'type': action['type'],
      if (action['type'] == 'advanceAiTurn') ...{
        'runtimeProfile': action['runtimeProfile'],
        'commandBudget': action['commandBudget'],
      },
      if (action.containsKey('expectedRevision'))
        'revision': action['expectedRevision'],
    });
    return delegate.requestJson(request);
  }

  @override
  Future<void> close() => delegate.close();
}

final class _SettingsStore implements ClientSettingsStore {
  _SettingsStore(ClientSettings? initialSettings)
    : value = (initialSettings ?? ClientSettings.defaults).copyWith(
        gamepad: const ClientGamepadSettings(enabled: false),
      );

  ClientSettings value;
  @override
  Future<ClientSettings> load() async => value;
  @override
  Future<void> save(ClientSettings settings) async => value = settings;
}

LocalMatchSetupView _setup(
  LocalTurnModeView mode,
  LocalPlayerControlView opponent,
) => LocalMatchSetupView(
  assets: LocalGameCatalog.entries.first.assets,
  fogEnabled: opponent == LocalPlayerControlView.human,
  turnMode: mode,
  participants: [
    LocalParticipantSetupView(
      id: 'player-1',
      name: 'Player',
      colorValue: 0xff3d5a80,
      country: LocalPlayerCountryView.poland,
      control: LocalPlayerControlView.human,
    ),
    LocalParticipantSetupView(
      id: 'player-2',
      name: 'Player 2',
      colorValue: 0xffee6c4d,
      country: LocalPlayerCountryView.japan,
      control: opponent,
      ai: opponent == LocalPlayerControlView.ai
          ? const LocalAiProfileView(seed: 42)
          : null,
    ),
  ],
);
