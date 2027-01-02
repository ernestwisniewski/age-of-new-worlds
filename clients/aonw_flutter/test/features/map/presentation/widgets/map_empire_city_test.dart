import 'dart:async';

import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/presentation/production_overlay.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_banner.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

part 'map_road_damage_navigation_checks.dart';
part 'map_repair_checks.dart';
part 'map_improvement_repair_checks.dart';

const _cityId = 'preview-city';
const _center = (col: 1, row: 1);
const _idle = 'idleCities';
const _economy = 'economy';
const _stability = 'stability';
final _buildings = find.byKey(
  const ValueKey(('empire-stability-buildings', _cityId)),
);
final _focus = find.byKey(const ValueKey(('empire-city', _cityId)));
final _production = find.byKey(const ValueKey(('empire-production', _cityId)));

void main() {
  _roadDamageNavigation();
  _repairPlanner();
  _fieldRepairs();
  for (final section in [_idle, _economy]) {
    group(section, () => _cityActions(section));
  }
  _escapeWithoutGamepad();
  _stabilityBuildings();
  for (final section in [_idle, _economy, _stability]) {
    testWidgets('catalog returns to the same $section row', (tester) async {
      final h = await _Harness.mount(tester, manual: true);
      final target = section == _stability ? _buildings : _production;
      await h.openCities(tester, section, target);
      final before = tester.getCenter(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(h.ready.interaction.production?.catalogOpen, isTrue);
      await tester.tap(find.byKey(const ValueKey('return-to-empire')));
      await tester.pumpAndSettle();
      expect(h.ready.interaction.production?.catalogOpen, isFalse);
      expect(h.ready.interaction.city?.cityId, _cityId);
      expect(find.byType(ProductionOverlay), findsNothing);
      expect(target.hitTestable(), findsOneWidget);
      expect(tester.getCenter(target), before);
      h.expectNoCommands();
    });
  }
}

void _stabilityBuildings() {
  for (final slowCity in [true, false]) {
    testWidgets(
      'closing the stability catalog during a read sticks, slowCity=$slowCity',
      (tester) async {
        final h = await _Harness.mount(tester, manual: true);
        final wait = Completer<void>();
        if (slowCity) {
          h.session.cityInspectionWait = wait.future;
        } else {
          h.session.productionOverviewWait = wait.future;
        }
        await h.openCities(tester, _stability, _buildings);
        await tester.tap(_buildings);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final overlay = find.byType(ProductionOverlay);
        expect(h.ready.interaction.city?.loading, slowCity);
        expect(h.ready.interaction.production?.loading, !slowCity);
        if (slowCity) {
          expect(tester.widget<ProductionOverlay>(overlay).enabled, isFalse);
          await tester.tap(find.byKey(const ValueKey('close-production')));
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pump();
        expect(h.ready.interaction.production?.catalogOpen, isFalse);
        wait.complete();
        await tester.pumpAndSettle();
        expect(overlay, findsNothing);
        expect(h.ready.interaction.production?.stabilityOnly, isFalse);
        expect(h.ready.interaction.production?.options, isNotNull);
        expect(h.ready.interaction.city?.inspection, isNotNull);
        h.expectNoCommands();
      },
    );
  }

  testWidgets(
    'stability opens only city buildings and allows the full catalog',
    (tester) async {
      final h = await _Harness.mount(tester, manual: true);
      await h.openCities(tester, _stability, _buildings);
      await tester.tap(_buildings);
      await tester.pumpAndSettle();
      expect(h.ready.empireOverview, isNull);
      expect(h.ready.interaction.city?.cityId, _cityId);
      expect(h.ready.interaction.production?.catalogOpen, isTrue);
      expect(h.ready.interaction.production?.stabilityOnly, isTrue);
      expect(
        find.byKey(const ValueKey('production-stability-empty')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('production-show-full-catalog')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('production-search')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(h.ready.interaction.production?.stabilityOnly, isFalse);
      h.controller.setProductionCatalogOpen(true);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('production-search')), findsOneWidget);
      h.expectNoCommands();
    },
  );

  testWidgets('a newer selection cancels the stability buildings shortcut', (
    tester,
  ) async {
    final h = await _Harness.mount(tester, manual: true);
    await h.openCities(tester, _stability, _buildings);
    await tester.tap(_buildings);
    h.controller.select((col: 2, row: 1));
    await tester.pumpAndSettle();
    expect(h.ready.interaction.selected, (col: 2, row: 1));
    expect(h.ready.interaction.production, isNull);
    expect(h.session.productionOverviewCalls, 0);
    h.expectNoCommands();
  });
}

void _cityActions(String section) {
  for (final readOnly in [false, true]) {
    testWidgets('focus and refocus preserve inspection, readOnly=$readOnly', (
      tester,
    ) async {
      final h = await _Harness.mount(tester, readOnly: readOnly);
      await h.openCities(tester, section, _focus);
      expect(_production, readOnly ? findsNothing : findsOneWidget);
      await tester.tap(_focus);
      await tester.pumpAndSettle();
      expect(h.ready.empireOverview, isNull);
      expect(find.byKey(const ValueKey('close-empire')), findsNothing);
      expect(h.ready.interaction.city?.cityId, _cityId);
      expect(h.ready.interaction.production?.catalogOpen, isFalse);
      final camera = h.game.mapCamera;
      final viewport = camera.debugTransform!.viewport;
      final middle = (x: viewport.width / 2, y: viewport.height / 2);
      expect(camera.hexAtScreen(middle), _center);
      camera.centerOnHex((col: 7, row: 3));
      expect(camera.hexAtScreen(middle), isNot(_center));
      await h.returnToList(tester, _focus);
      await tester.tap(_focus);
      await tester.pumpAndSettle();
      expect(camera.hexAtScreen(middle), _center);
      expect(h.session.productionOverviewCalls, 1);
      h.expectNoCommands();
    });
  }

  for (final keyboard in [false, true]) {
    testWidgets(
      'idle production releases Empire and opens the catalog, keyboard=$keyboard',
      (tester) async {
        final h = await _Harness.mount(tester);
        await h.openCities(tester, section, _production);
        final queries = h.session.pendingTurnActionsRevisions.length;
        if (keyboard) {
          final label = find.descendant(
            of: _production,
            matching: find.byType(Text),
          );
          Focus.of(tester.element(label)).requestFocus();
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        } else {
          await tester.tap(_production);
        }
        await tester.pumpAndSettle();
        expect(h.ready.empireOverview, isNull);
        expect(h.session.pendingTurnActionsRevisions, hasLength(queries + 1));
        expect(h.ready.interaction.city?.cityId, _cityId);
        expect(h.ready.interaction.production?.catalogOpen, isTrue);
        expect(find.byKey(const ValueKey('production-modal')), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(h.ready.interaction.production?.catalogOpen, isFalse);
        expect(h.ready.interaction.city?.cityId, _cityId);
        expect(h.ready.empireOverview, isNull);
        await h.returnToList(tester, _production);
        h.expectNoCommands();
      },
    );
  }

  _guardedProduction(section);
}

void _escapeWithoutGamepad() {
  for (final catalog in [false, true]) {
    testWidgets(
      'Escape closes the focused panel without a gamepad, catalog=$catalog',
      (tester) async {
        final h = await _Harness.mount(tester, gamepad: false);
        await h.openCities(tester, _idle, catalog ? _production : _focus);
        if (catalog) {
          await tester.tap(_production);
          await tester.pumpAndSettle();
        }
        final close = find.byKey(
          ValueKey(catalog ? 'close-production' : 'close-empire'),
        );
        final icon = tester.widget<IconButton>(close).icon;
        final node = Focus.of(
          tester.element(
            find.descendant(of: close, matching: find.byWidget(icon)),
          ),
        );
        node.requestFocus();
        await tester.pumpAndSettle();
        expect(node.hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(close, findsNothing);
        expect(h.ready.empireOverview, isNull);
        if (catalog) {
          expect(h.ready.interaction.city?.cityId, _cityId);
          expect(h.ready.interaction.production?.catalogOpen, isFalse);
        }
        h.expectNoCommands();
      },
    );
  }
}

void _guardedProduction(String section) {
  testWidgets('a city no longer in pending work cannot open the catalog', (
    tester,
  ) async {
    final h = await _Harness.mount(tester, manual: true);
    await h.openCities(tester, section, _production);
    final queries = h.session.pendingTurnActionsRevisions.length;
    h.session.pendingTurnActionsResult = PendingTurnActionsView(
      stamp: h.ready.recipient.stamp,
      actorPlayerId: h.ready.recipient.actorPlayerId,
      canActivate: true,
      actions: const [PendingResearchTurnActionView()],
    );
    await tester.tap(_production);
    await tester.pumpAndSettle();
    expect(h.session.pendingTurnActionsRevisions, hasLength(queries + 1));
    expect(h.ready.interaction.production, isNull);
    expect(h.ready.interaction.researchFocused, isFalse);
    h.controller.selectCity(_cityId);
    await tester.pumpAndSettle();
    expect(h.ready.interaction.city?.cityId, _cityId);
    expect(find.byTooltip('Return to empire'), findsNothing);
    h.expectNoCommands();
  });

  testWidgets('a newer selection cancels the queued catalog shortcut', (
    tester,
  ) async {
    final h = await _Harness.mount(tester, manual: true);
    await h.openCities(tester, section, _production);
    final queries = h.session.pendingTurnActionsRevisions.length;
    await tester.tap(_production);
    h.controller.select((col: 2, row: 1));
    await tester.pumpAndSettle();
    expect(h.ready.interaction.selected, (col: 2, row: 1));
    expect(h.ready.interaction.production, isNull);
    expect(h.session.pendingTurnActionsRevisions, hasLength(queries));
    h.expectNoCommands();
  });
}

final class _Harness {
  _Harness(this.session, this.controller);
  final FakeGameSession session;
  final MapPresentationController controller;
  final game = AonwFlameGame();
  GameSessionReady get ready => controller.state as GameSessionReady;

  static Future<_Harness> mount(
    WidgetTester tester, {
    bool readOnly = false,
    bool manual = false,
    bool researchOnly = false,
    bool gamepad = true,
    List<RoadView> roads = const [],
    List<FieldImprovementView> fields = const [],
    _RepairWorkers? workers,
    Locale locale = const Locale('en'),
  }) async {
    final scene = testMapScene(
      cols: 10,
      rows: 6,
      cities: [testCityView()],
      pendingAction: researchOnly ? const PendingResearchSelectionView() : null,
      roads: roads,
      fieldImprovements: fields,
      units: workers?.units ?? const [],
    );
    final session = FakeGameSession.success(
      scene,
      cityInspection: testCityInspectionView(),
    );
    session.pendingTurnActionsResult = PendingTurnActionsView(
      stamp: scene.player.stamp,
      actorPlayerId: scene.player.actorPlayerId,
      canActivate: true,
      actions: [
        const PendingResearchTurnActionView(),
        if (!researchOnly)
          const PendingCityProductionTurnActionView(
            cityId: _cityId,
            coordinate: _center,
          ),
      ],
    );
    final capabilities = testGameSessionCapabilities(
      session,
      workers: workers,
      empire: FakeEmpireOverviewSession(
        player: scene.player,
        onInspect: (_) async => _idleOverview(),
      ),
    );
    final controller = MapPresentationController(
      capabilities: readOnly
          ? capabilities.forViewer(map: session)
          : capabilities,
    );
    final harness = _Harness(session, controller);
    addTearDown(controller.dispose);
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    await settings.load();
    if (manual || !gamepad) {
      await settings.update(
        settings.settings.copyWith(
          gamepad: settings.settings.gamepad.copyWith(enabled: gamepad),
          automation: manual
              ? const ClientAutomationSettings(advanceActions: false)
              : settings.settings.automation,
        ),
      );
    }
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ClientSettingsScope(
        controller: settings,
        child: LocalizedTestApp(
          locale: locale,
          home: MediaQuery(
            data: MediaQueryData(
              textScaler: TextScaler.linear(
                tester.platformDispatcher.textScaleFactor,
              ),
              size: const Size(390, 844),
              disableAnimations: true,
            ),
            child: Scaffold(
              body: MapScreen(
                controller: controller,
                flameGameFactory: () => harness.game,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return harness;
  }

  Future<void> openCities(
    WidgetTester tester,
    String section,
    Finder target,
  ) async {
    await tester.tap(find.byKey(const ValueKey('open-empire')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(('empire-filter', section))));
    await tester.pumpAndSettle();
    if (section == _economy || section == _stability) {
      // On phones the overview totals can push the city below the fold.
      await tester.scrollUntilVisible(
        target,
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const ValueKey('empire-overview-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
    }
    expect(target.hitTestable(), findsOneWidget);
  }

  Future<void> returnToList(WidgetTester tester, Finder target) async {
    expect(find.byTooltip('Return to empire'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('open-empire')));
    await tester.pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget);
    expect(ready.empireOverview, isNotNull);
  }

  void expectNoCommands() {
    expect(session.productionCommandCalls, 0);
    expect(session.cityCommandCalls, 0);
    expect(session.endTurnCalls, 0);
  }
}

EmpireOverviewView _idleOverview() => EmpireOverviewView(
  stamp: testSessionStamp(),
  statistics: const EmpireStatisticsView(
    units: 0,
    readyUnits: 0,
    orderedUnits: 0,
    waitingUnits: 0,
    cities: 1,
    population: 1,
    buildings: 0,
    territoryHexes: 1,
    producingCities: 0,
    storedArtifacts: 0,
  ),
  units: const [],
  cities: const [
    EmpireCitySummaryView(
      cityId: _cityId,
      population: 1,
      buildings: 0,
      territoryHexes: 1,
      storedArtifacts: 0,
      producing: false,
      food: 3,
      production: 2,
      gold: 1,
      defense: 2,
      science: 0,
    ),
  ],
);
