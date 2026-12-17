import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_session_port.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../../support/test_map_input_source.dart';

const _cityId = 'preview-city';
const _dialog = ValueKey('production-change-dialog');
const _catalog = ValueKey('production-modal');

enum _Cancel { escape, gamepad, button }

void main() {
  for (final cancel in _Cancel.values) {
    testWidgets('${cancel.name} cancels only the production change', (
      tester,
    ) async {
      final (session, input) = await _openChange(tester);
      switch (cancel) {
        case _Cancel.escape:
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        case _Cancel.gamepad:
          input.add(MapInputCommand.cancel);
        case _Cancel.button:
          await tester.tap(
            find.byKey(const ValueKey('production-change-cancel')),
          );
      }
      await tester.pumpAndSettle();
      expect(find.byKey(_dialog), findsNothing);
      expect(find.byKey(_catalog), findsOneWidget);
      expect(_produceButton().hitTestable(), findsOneWidget);
      expect(session.productionCommandCalls, 0);
      expect(session.endTurnCalls, 0);
    });
  }

  testWidgets('confirm sends the selected building and city exactly once', (
    tester,
  ) async {
    final (session, _) = await _openChange(tester);
    await tester.tap(find.byKey(const ValueKey('production-change-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(_dialog), findsNothing);
    expect(session.productionCommandCalls, 1);
    expect(session.lastProductionExpectedRevision, 0);
    final action = session.lastProductionAction;
    expect(action, isA<StartBuildingActionView>());
    expect((action as StartBuildingActionView).building, 'granary');
    expect(action.cityId, _cityId);
    expect(session.endTurnCalls, 0);
  });
}

Finder _produceButton() => find.descendant(
  of: find.byKey(
    const ValueKey(('production-choice', StartBuildingActionView, 'granary')),
  ),
  matching: find.byType(FilledButton),
);

Future<(FakeGameSession, TestMapInputSource)> _openChange(
  WidgetTester tester,
) async {
  final session = _session();
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(session),
  );
  final input = TestMapInputSource();
  addTearDown(controller.dispose);
  addTearDown(input.close);
  await tester.binding.setSurfaceSize(const Size(1200, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MapScreen(controller: controller, inputSource: input),
    ),
  );
  await tester.pumpAndSettle();
  controller.selectCity(_cityId);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('open-production')));
  await tester.pumpAndSettle();
  expect(find.byKey(_catalog), findsOneWidget);
  expect(find.byKey(_dialog), findsNothing);
  final produce = _produceButton();
  await tester.ensureVisible(produce);
  await tester.pumpAndSettle();
  await tester.tap(produce);
  await tester.pumpAndSettle();
  expect(find.byKey(_dialog), findsOneWidget);
  expect(session.productionCommandCalls, 0);
  return (session, input);
}

FakeGameSession _session() => FakeGameSession.success(
  testMapScene(cities: [_city('workshop')]),
  cityInspection: testCityInspectionView(cityId: _cityId),
  productionOverviewResults: [
    _overview(0, 'workshop'),
    _overview(1, 'granary'),
  ],
  productionResult: ProductionCommandResultView.accepted(
    player: PlayerMapView.preview(
      actorPlayerId: 'preview-player',
      stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
      turn: 1,
      pendingAction: null,
      units: const [],
      cities: [_city('granary')],
    ),
  ),
);

CityView _city(String target) => CityView(
  id: _cityId,
  ownerPlayerId: 'preview-player',
  name: 'Kraków',
  center: const (col: 1, row: 1),
  visibleControlledHexes: const [(col: 1, row: 1)],
  hitPoints: 10,
  ownedDetails: OwnedCityDetailsView(
    population: 1,
    storedFood: 0,
    maxHexes: 4,
    territoryRadius: 2,
    workedHexes: const [],
    preferredExpansionHex: null,
    productionQueue: CityProductionQueueView(
      targetKind: 'building',
      target: target,
      investedProduction: 6,
      resourceAllocation: const {},
    ),
  ),
);

ProductionOverviewFixture _overview(int revision, String target) {
  final stamp = testSessionStamp(
    revision: revision,
    stateDigest: revision == 0 ? null : 'd' * 64,
  );
  return (
    options: ProductionOptionsView(
      stamp: stamp,
      cityId: _cityId,
      currentTarget: BuildingProductionTargetView(target),
      investedProduction: 6,
      productionOverflow: 0,
      rushQuote: const ProductionRushQuoteView(
        production: 12,
        goldCost: 24,
        blocker: null,
      ),
      buildings: [
        for (final id in ['granary', 'workshop'])
          ProductionOptionView(
            target: BuildingProductionTargetView(id),
            cost: 18,
            blocker: null,
            availability: const ProductionAvailabilityView(
              requiredTechnology: null,
              technologyUnlocked: true,
              completedInCity: false,
            ),
            forecast: const ProductionForecastView(
              investedProduction: 6,
              productionPerTurn: 3,
              estimatedTurns: 4,
              projectOutput: null,
              spawnBlocked: false,
            ),
          ),
      ],
      units: const [],
      projects: const [],
      wonders: const [],
      specializations: const [],
    ),
    resources: StrategicResourceProjectionView(
      stamp: stamp,
      playerId: 'preview-player',
      output: const [],
      sources: const [],
    ),
  );
}
