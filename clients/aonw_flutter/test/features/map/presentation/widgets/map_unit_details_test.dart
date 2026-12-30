import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

final _card = find.byKey(const ValueKey('map-unit-details'));
final _close = find.byKey(const ValueKey('close-hex-inspection'));
final _description = find.byKey(
  const ValueKey(('map-selection-context-token', 0)),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  testWidgets(
    'description inspects the unit and leaves the plotted route intact',
    (tester) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        selectedHealth: (7, 11),
      );
      await _mount(tester, fixture);
      if (!fixture.ready.interaction.moveTargeting) {
        fixture.controller.toggleMoveTargeting();
        await tester.pumpAndSettle();
      }
      fixture.controller.select((col: 1, row: 0));
      await tester.pumpAndSettle();
      final before = fixture.ready.interaction;
      expect(before.route, isNotNull);
      await _open(tester);
      final state = fixture.ready.inspection as UnitInspectionReady;
      expect(state.unit, same(fixture.unit));
      final l10n = tester.element(_card).aonwL10n;
      for (final label in [
        'Legio I',
        l10n.productionUnitDescription('warrior'),
        '7/11',
        '6/6',
      ]) {
        expect(
          find.descendant(of: _card, matching: find.text(label)),
          findsOneWidget,
        );
      }
      expect(
        find.textContaining(l10n.hexInspectionTerrain('ocean').toUpperCase()),
        findsOneWidget,
      );
      expect(fixture.inspection.requests, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(fixture.ready.interaction, same(before));
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('viewer can inspect a unit without issuing orders', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.soldier);
    final viewer = MapPresentationController.viewer(
      capabilities: testGameSessionCapabilities(fixture.session),
      scene: fixture.scene,
    );
    addTearDown(viewer.dispose);
    await _mount(tester, fixture, viewer: viewer);
    viewer.selectUnit(fixture.unit.id);
    await tester.pumpAndSettle();
    await _open(tester);
    expect(
      find.descendant(of: _card, matching: find.text('8/10')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('confirm-move')), findsNothing);
    expect(
      find.byKey(const ValueKey('unit-move-targeting')).hitTestable(),
      findsNothing,
    );
    expect(viewer.canToggleMoveTargeting, isFalse);
    await tester.tap(_close);
    await tester.pumpAndSettle();
    expect(_card, findsNothing);
    expect(fixture.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  _supplyTests();

  for (final carried in [true, false]) {
    testWidgets('artifact must belong to this unit (carried: $carried)', (
      tester,
    ) async {
      const artifactId = 'carried-artifact-id';
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        carriedArtifactId: artifactId,
        artifacts: [
          WorldArtifactView(
            id: artifactId,
            kind: WorldArtifactKindView.heroSword,
            location: CarriedArtifactLocationView(
              carried ? 'toolbar-unit' : 'other',
            ),
          ),
        ],
      );
      await _mount(tester, fixture);
      await _open(tester);
      final l10n = tester.element(_card).aonwL10n;
      expect(
        find.descendant(
          of: _card,
          matching: find.textContaining(
            l10n.artifactName('heroSword'),
            findRichText: true,
          ),
        ),
        carried ? findsOneWidget : findsNothing,
      );
      expect(find.textContaining(artifactId, findRichText: true), findsNothing);
    });
  }

  for (final size in [const Size(320, 568), const Size(667, 320)]) {
    testWidgets('worker details scroll and dismiss at 200% in $size', (
      tester,
    ) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.worker,
        hasKnownHealth: false,
        workerJob: size.width < size.height
            ? const FieldImprovementJobView(
                target: (col: 0, row: 0),
                improvement: FieldImprovementKind.farm,
                remainingTurns: 1,
                totalTurns: 3,
              )
            : const RoadConstructionJobView(
                target: (col: 0, row: 0),
                remainingTurns: 1,
                totalTurns: 3,
              ),
      );
      await _mount(tester, fixture, size: size, scale: 2);
      final interaction = fixture.ready.interaction;
      await _open(tester);
      final l10n = tester.element(_card).aonwL10n;
      final work = size.width < size.height
          ? l10n.presentationName('farm')
          : l10n.activityText('road');
      for (final text in [work, '2/3']) {
        expect(
          find.descendant(of: _card, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: _card,
          matching: find.text(l10n.cityText('health')),
        ),
        findsNothing,
      );
      final charges = find.descendant(
        of: _card,
        matching: find.textContaining(
          l10n.workerText('buildCharges'),
          findRichText: true,
        ),
      );
      await tester.ensureVisible(charges);
      await tester.pumpAndSettle();
      expect(charges.hitTestable(), findsOneWidget);
      await tester.ensureVisible(_close);
      await tester.pumpAndSettle();
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      await _open(tester);
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(_card, findsNothing);
      expect(fixture.ready.interaction, same(interaction));
      expect(fixture.session.workerCommandCalls, 0);
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }
}

void _supplyTests() {
  const road = ArmySupplyView(
    status: ArmySupplyStatusView.road,
    source: (col: 0, row: 0),
    distance: 0,
    range: 1,
    recoveryPerTurn: 2,
  );
  for (final (supply, size, scale, label, range) in [
    (
      toolbarCitySupply,
      const Size(1280, 800),
      1.0,
      'Zaopatrzenie z miasta',
      'Pole (1, 0) · Odległość 1 · Zasięg 2',
    ),
    (
      road,
      const Size(320, 568),
      2.0,
      'Zaopatrzenie drogą',
      'Pole (0, 0) · Odległość 0 · Zasięg 1',
    ),
  ]) {
    testWidgets('supply source and recovery fit $size at x$scale', (
      tester,
    ) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        supply: supply,
      );
      await _mount(tester, fixture, size: size, scale: scale);
      expect(find.text(label), findsNothing);
      final interaction = fixture.ready.interaction;
      await _open(tester);
      for (final text in [label, range, 'Po umocnieniu · +2 PŻ/turę']) {
        final line = find.descendant(of: _card, matching: find.text(text));
        await tester.ensureVisible(line);
        await tester.pumpAndSettle();
        expect(line.hitTestable(), findsOneWidget);
      }
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(fixture.ready.interaction, same(interaction));
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('updated supply replaces old coordinates and healing rate', (
    tester,
  ) async {
    await _pumpSupply(tester, toolbarCitySupply);
    expect(find.textContaining('(1, 0)'), findsOneWidget);
    expect(find.textContaining('+2 HP/turn'), findsOneWidget);
    await _pumpSupply(tester, toolbarCutSupply);
    expect(find.text('Supply cut off by an enemy blockade'), findsOneWidget);
    expect(find.textContaining('(1, 0)'), findsNothing);
    expect(find.textContaining('+2 HP/turn'), findsNothing);
    expect(find.text('While fortified · +1 HP/turn'), findsOneWidget);
    await _pumpSupply(
      tester,
      const ArmySupplyView(
        status: ArmySupplyStatusView.outOfRange,
        source: null,
        distance: null,
        range: null,
        recoveryPerTurn: 1,
      ),
    );
    expect(find.text('Out of supply range'), findsOneWidget);
    expect(find.textContaining('blockade'), findsNothing);
    expect(find.textContaining('Distance'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a nearby isolated city explains how to restore supply', (
    tester,
  ) async {
    await _pumpSupply(
      tester,
      const ArmySupplyView(
        status: ArmySupplyStatusView.noRoad,
        source: null,
        distance: null,
        range: null,
        recoveryPerTurn: 1,
      ),
    );
    expect(
      find.text('Supply needs one of your open roads next to the city center'),
      findsOneWidget,
    );
    expect(find.text('While fortified · +1 HP/turn'), findsOneWidget);
    expect(find.textContaining('Distance'), findsNothing);
    expect(find.textContaining('blockade'), findsNothing);
    expect(find.text('Out of supply range'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'private supply requires current options for this controlled unit',
    (tester) async {
      final supply = find.byKey(const ValueKey('map-unit-supply'));
      await _pumpSupply(tester, road);
      expect(supply, findsOneWidget);
      await _pumpSupply(tester, road, owner: 'other-player');
      expect(supply, findsNothing);
      await _pumpSupply(tester, road, revision: 1);
      expect(supply, findsNothing);
      await _pumpSupply(tester, road, loading: true);
      expect(supply, findsNothing);
      await _pumpSupply(tester, road, optionsId: 'other-unit');
      expect(supply, findsNothing);
      await _pumpSupply(tester, null);
      expect(supply, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pumpSupply(
  WidgetTester tester,
  ArmySupplyView? supply, {
  String owner = 'preview-player',
  int revision = 0,
  bool loading = false,
  String optionsId = 'preview-commander',
}) async {
  final unit = testVisibleUnit(ownerPlayerId: owner);
  final deck = ActionDeckViewState(
    unitId: unit.id,
    loading: loading,
    options: UnitActionOptionsView(
      unitId: optionsId,
      stamp: testSessionStamp(revision: revision),
      canFortify: true,
      canHeal: false,
      canSkip: true,
      canCancel: false,
      movementUnitsPerPoint: 2,
      supply: supply,
    ),
  );
  await tester.pumpWidget(
    LocalizedTestApp(
      theme: AonwTheme.dark,
      home: Scaffold(
        body: Stack(
          children: [
            MapUnitDetails(
              scene: testMapScene(units: [unit]),
              unit: unit,
              interaction: MapInteractionState(
                selectedUnitId: unit.id,
                actionDeck: deck,
              ),
              onClose: () {},
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(_card, findsOneWidget);
}

Future<void> _open(WidgetTester tester) async {
  await tester.ensureVisible(_description);
  await tester.pumpAndSettle();
  await tester.tap(_description);
  await tester.pumpAndSettle();
  expect(_card, findsOneWidget);
  expect(_close.hitTestable(), findsOneWidget);
}

Future<void> _mount(
  WidgetTester tester,
  SelectionToolbarFixture fixture, {
  Size size = const Size(390, 844),
  double scale = 1,
  MapPresentationController? viewer,
}) async {
  await fixture.pump(tester, size: size, textScale: scale);
  await tester.pumpWidget(
    LocalizedTestApp(
      theme: AonwTheme.dark,
      locale: const Locale('pl'),
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: MapScreen(
              controller: viewer ?? fixture.controller,
              autoLoad: false,
              onReturnToMenu: () {},
              onOpenSettings: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
