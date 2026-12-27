import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_sprite_thumbnail.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_entity_rows.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/stored_unit_route_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_target_feedback_test_fixture.dart';
import '../../support/map_test_fixture.dart';

const _id = 'first-unit';
const _target = (col: 2, row: 1);
final _focus = find.byKey(const ValueKey(('empire-unit', _id)));
final _commander = testVisibleUnit(
  id: _id,
  name: ' Julian ',
  movementUnits: 10,
  hitPoints: 7,
  maximumHitPoints: 10,
);

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(
    () => frames.preload([
      for (final kind in [
        VisibleUnitKind.commander,
        VisibleUnitKind.scout,
        VisibleUnitKind.merchant,
      ])
        MapSpriteCatalog.idleUnitSequence(kind).frame(0),
    ]),
  );

  testWidgets('a named unit shows its type, readiness and exact map action', (
    tester,
  ) async {
    final selected = <String>[];
    await tester.pumpWidget(_app(_commander, onUnit: selected.add));
    final l10n = tester.element(_focus).aonwL10n;
    expect(find.text('Julian'), findsOneWidget);
    expect(find.text(l10n.presentationName('commander')), findsOneWidget);
    expect(find.text(l10n.empireText('ready')), findsOneWidget);
    expect(find.text('Move 2.5'), findsOneWidget);
    expect(find.text('HP 7/10'), findsOneWidget);
    expect(find.byType(AonwSpriteThumbnail), findsOneWidget);
    expect(find.byTooltip(l10n.empireShowUnitTooltip), findsOneWidget);
    expect(selected, isEmpty);
    await tester.tap(_focus);
    expect(selected, [_id]);
  });

  testWidgets(
    'search and title share translated defaults and omit unknown stats',
    (tester) async {
      final unit = testVisibleUnit(id: _id, name: 'Commander', hitPoints: 3);
      await tester.pumpWidget(
        _app(
          unit,
          language: 'pl',
          factor: null,
          work: UnitWorkStateView.waiting,
        ),
      );
      final l10n = tester.element(_focus).aonwL10n;
      final label = EmpireUnitRow.displayName(l10n, unit);
      expect(label, l10n.presentationName('commander'));
      expect(find.text(label), findsOneWidget);
      expect(find.text(l10n.empireStatsNoMovement), findsOneWidget);
      expect(find.textContaining('HP'), findsNothing);
      expect(find.textContaining('Ruch'), findsNothing);
      expect(EmpireUnitRow.displayName(l10n, _commander), 'Julian');
      expect(
        EmpireUnitRow.displayName(
          l10n,
          testVisibleUnit(
            name: 'Heavy Infantry',
            kind: VisibleUnitKind.heavyInfantry,
          ),
        ),
        l10n.presentationName('heavyInfantry'),
      );
    },
  );

  for (final merchant in [false, true]) {
    testWidgets(
      'discloses a destination name only in sight, merchant=$merchant',
      (tester) async {
        final unit = _traveler(merchant);
        final city = testCityView(
          id: 'port',
          name: 'Asti',
          center: _target,
          owned: false,
          ownerPlayerId: 'other',
        );
        final player = testMapScene(units: [unit], cities: [city]).player;
        final order = merchant ? 'Trade route' : 'En route';
        await tester.pumpWidget(
          _app(unit, player: player, work: UnitWorkStateView.ordered),
        );
        expect(find.text('$order → Asti'), findsOneWidget);
        final fog = MapFogView(
          enabled: true,
          visibleHexes: [unit.coordinate],
          discoveredHexes: [unit.coordinate, _target],
        );
        await tester.pumpWidget(
          _app(
            unit,
            player: targetFeedbackPlayer(player, fog: fog),
            work: UnitWorkStateView.ordered,
          ),
        );
        expect(find.text('$order → Southeast'), findsOneWidget);
        expect(find.textContaining('Asti'), findsNothing);
        expect(find.textContaining('port'), findsNothing);
        expect(find.textContaining('2, 1'), findsNothing);
      },
    );
  }

  testWidgets('stale summaries cannot focus a missing or foreign unit', (
    tester,
  ) async {
    for (final units in [
      <VisibleUnitView>[],
      [testVisibleUnit(id: _id, ownerPlayerId: 'other')],
      [testVisibleUnit(id: _id, kind: VisibleUnitKind.archer)],
    ]) {
      await tester.pumpWidget(
        _app(_commander, player: testMapScene(units: units).player),
      );
      expect(_focus, findsNothing);
      expect(find.byType(AonwSpriteThumbnail), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  for (final language in ['de', 'en', 'es', 'fr', 'nl', 'pl']) {
    testWidgets('a narrow card wraps orders and metrics at 200% in $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final scout = testVisibleUnit(
        id: _id,
        kind: VisibleUnitKind.scout,
        name: 'Aleksander Wielki',
        posture: VisibleUnitPosture.autoExploring,
        hitPoints: 17,
        maximumHitPoints: 20,
      );
      await tester.pumpWidget(
        _app(
          scout,
          language: language,
          scale: 2,
          work: UnitWorkStateView.ordered,
        ),
      );
      await tester.pumpAndSettle();
      final l10n = tester.element(_focus).aonwL10n;
      expect(find.text(l10n.empireText('autoExploring')), findsOneWidget);
      expect(find.textContaining('17/20'), findsOneWidget);
      expect(_focus.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

VisibleUnitView _traveler(bool merchant) => VisibleUnitView(
  id: _id,
  ownerPlayerId: 'preview-player',
  kind: merchant ? VisibleUnitKind.merchant : VisibleUnitKind.scout,
  name: '',
  coordinate: (col: 0, row: 0),
  movementUnits: 0,
  posture: VisibleUnitPosture.active,
  queuedTarget: merchant ? null : _target,
  merchantRoute: merchant
      ? StoredUnitRouteView(
          kind: StoredUnitRouteKind.merchant,
          target: _target,
          steps: const [],
          roadStepIndices: const [],
          stepTurns: const [],
          destinationCityId: 'port',
        )
      : null,
);

Widget _app(
  VisibleUnitView unit, {
  String language = 'en',
  double scale = 1,
  int? factor = 4,
  UnitWorkStateView work = UnitWorkStateView.ready,
  ValueChanged<String>? onUnit,
  PlayerMapView? player,
}) => LocalizedTestApp(
  locale: Locale(language),
  theme: AonwTheme.dark,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            EmpireUnitRow(
              showSprite: true,
              summary: EmpireUnitSummaryView(
                unitId: _id,
                kind: unit.kind,
                work: work,
              ),
              player: player ?? testMapScene(units: [unit]).player,
              movementUnitsPerPoint: factor,
              onUnit: onUnit ?? (_) => fail('Unexpected unit selection'),
            ),
          ],
        ),
      ),
    ),
  ),
);
