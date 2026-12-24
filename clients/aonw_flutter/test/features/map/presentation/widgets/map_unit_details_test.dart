import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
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
