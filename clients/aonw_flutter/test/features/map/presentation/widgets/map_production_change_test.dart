import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_session_port.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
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

const _fade = ValueKey('production-change-fade');

void main() {
  testWidgets(
    'the confirmation dims and blocks the catalog through the 150 ms fade',
    (tester) async {
      final (session, _) = await _openChange(tester, settle: false);
      double opacity() =>
          tester.widget<FadeTransition>(find.byKey(_fade)).opacity.value;
      expect(opacity(), 0);
      expect(_produceButton().hitTestable(), findsNothing);
      final barrier = tester
          .widgetList<ModalBarrier>(find.byType(ModalBarrier))
          .last;
      expect(barrier.color, Colors.black54);
      expect(barrier.dismissible, isTrue);
      await tester.pump(const Duration(milliseconds: 75));
      expect(opacity(), closeTo(Curves.easeOut.transform(.5), .001));
      await tester.pump(const Duration(milliseconds: 75));
      expect(opacity(), 1);
      final confirm = tester.widget<TextButton>(
        find.byKey(const ValueKey('production-change-confirm')),
      );
      await tester.tapAt(const Offset(20, 40));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      expect(opacity(), closeTo(Curves.easeOut.transform(.5), .001));
      expect(_produceButton().hitTestable(), findsNothing);
      confirm.onPressed!();
      await tester.pumpAndSettle();
      expect(session.productionCommandCalls, 0);
      expect(find.byKey(_dialog), findsNothing);
      expect(_produceButton().hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'reduced motion shows and dismisses the confirmation in one frame',
    (tester) async {
      final (session, _) = await _openChange(
        tester,
        settle: false,
        reducedMotion: true,
      );
      expect(tester.widget<FadeTransition>(find.byKey(_fade)).opacity.value, 1);
      await tester.tap(find.byKey(const ValueKey('production-change-cancel')));
      await tester.pump();
      expect(find.byKey(_dialog), findsNothing);
      expect(session.productionCommandCalls, 0);
      await tester.pumpAndSettle();
    },
  );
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
    final dialog = find.byKey(_dialog);
    final l10n = tester.element(dialog).aonwL10n;
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('Kraków'), findsOneWidget);
    expect(inDialog(l10n.cityContentName('workshop')), findsOneWidget);
    expect(inDialog(l10n.cityContentName('granary')), findsOneWidget);
    expect(inDialog(l10n.productionTurns(4)), findsNWidgets(2));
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
  WidgetTester tester, {
  bool settle = true,
  bool reducedMotion = false,
}) async {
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
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reducedMotion),
          child: MapScreen(controller: controller, inputSource: input),
        ),
      ),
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
  await tester.pump();
  if (settle) await tester.pumpAndSettle();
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
