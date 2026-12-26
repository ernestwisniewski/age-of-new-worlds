import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_sprite_thumbnail.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/army/presentation/army_detail_panel.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/hex_object_inspection_content.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

final _total = find.byKey(const ValueKey('army-total'));
final _target = find.byKey(
  const ValueKey(('army-detachment-target', 'warrior')),
);

void main() {
  testWidgets(
    'disclosed rows use localized names counts sprites and fallback',
    (tester) async {
      final fixture = _ArmyPanelFixture(
        troops: const [
          VisibleArmyTroopView(kind: 'warrior', count: 1234),
          VisibleArmyTroopView(kind: 'archer', count: 3),
          VisibleArmyTroopView(kind: 'settler', count: 2),
          VisibleArmyTroopView(kind: 'future-kind', count: 7),
        ],
      );
      await fixture.pump(tester);
      for (final name in [
        'Wojownik',
        'Łucznik',
        'Osadnik',
        'Nieznany oddział',
      ]) {
        expect(find.text(name), findsOneWidget);
      }
      expect(
        _count(tester, 'warrior'),
        NumberFormat.decimalPattern('pl').format(1234),
      );
      expect(_count(tester, 'future-kind'), '7');
      expect(
        tester.widget<Text>(_total).data,
        contains(NumberFormat.decimalPattern('pl').format(1246)),
      );
      final frames = tester
          .widgetList<AonwSpriteThumbnail>(find.byType(AonwSpriteThumbnail))
          .map((widget) => widget.frame);
      expect(frames, [
        MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.warrior).frame(0),
        MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.archer).frame(0),
        MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.settler).frame(0),
      ]);
      expect(
        _button(tester, LogisticsTroopKindView.warrior).onPressed,
        isNotNull,
      );
      expect(_button(tester, LogisticsTroopKindView.archer).onPressed, isNull);
      expect(
        _button(tester, LogisticsTroopKindView.warrior).tooltip,
        contains('Południowy wschód'),
      );
      expect(fixture.actions, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'only a legal detachment shows the direction before the player taps',
    (tester) async {
      final fixture = _ArmyPanelFixture(
        troops: const [
          VisibleArmyTroopView(kind: 'warrior', count: 11),
          VisibleArmyTroopView(kind: 'archer', count: 3),
        ],
      );
      await fixture.pump(tester);
      final l10n = tester.element(_total).aonwL10n;
      final name = l10n.presentationName('warrior');
      expect(
        find.bySemanticsLabel(l10n.armyTroopCount(name, '11')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(name), findsNothing);
      expect(
        tester.widget<Text>(_target).data,
        contains(l10n.locationDirection('southEast')),
      );
      expect(
        find.byKey(const ValueKey(('army-detachment-target', 'archer'))),
        findsNothing,
      );
      expect(find.textContaining('1, 0'), findsNothing);
      expect(fixture.actions, isEmpty);
      await tester.tap(
        find.byWidget(_button(tester, LogisticsTroopKindView.warrior)),
      );
      await tester.pumpAndSettle();
      final action = fixture.actions.single as DetachTroopActionView;
      expect(action.unitId, fixture.unit.id);
      expect(action.troopKind, LogisticsTroopKindView.warrior);
      expect(_count(tester, 'warrior'), '11');
      expect(tester.widget<Text>(_total).data, contains('14'));
    },
  );

  testWidgets('previous commander feedback does not follow a new selection', (
    tester,
  ) async {
    final fixture = _ArmyPanelFixture();
    fixture.logistics = const UnitLogisticsState(
      unitId: 'previous-commander',
      failure: UnitLogisticsFailureView.rejected(
        UnitLogisticsRejectionCodeView.troopNotAvailable,
      ),
    );
    await fixture.pump(tester);
    expect(find.byKey(const ValueKey('army-logistics-error')), findsNothing);
    expect(_target, findsNothing);
    expect(_button(tester, LogisticsTroopKindView.warrior).onPressed, isNull);
    expect(_count(tester, 'warrior'), '11');
  });

  for (final language in ['pl', 'en', 'fr', 'es', 'de', 'nl']) {
    testWidgets('army totals and split targets wrap at 200% in $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 420);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final fixture = _ArmyPanelFixture(
        troops: const [
          VisibleArmyTroopView(kind: 'warrior', count: 1234567),
          VisibleArmyTroopView(kind: 'future-kind', count: 2),
        ],
      );
      await fixture.pump(tester, locale: Locale(language), scale: 2);
      final l10n = tester.element(_total).aonwL10n;
      final format = NumberFormat.decimalPattern(language);
      expect(
        tester.widget<Text>(_total).data,
        contains(format.format(1234569)),
      );
      expect(_count(tester, 'warrior'), format.format(1234567));
      expect(find.text(l10n.armyUnknownTroop), findsOneWidget);
      final split = find.byWidget(
        _button(tester, LogisticsTroopKindView.warrior),
      );
      await tester.ensureVisible(split);
      await tester.pumpAndSettle();
      expect(split.hitTestable(), findsOneWidget);
      expect(tester.getSize(split).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'current disclosed unit replaces stale widget counts at same stamp',
    (tester) async {
      final fixture = _ArmyPanelFixture();
      await fixture.pump(tester);
      expect(_count(tester, 'warrior'), '11');
      fixture.player = _player(
        testVisibleUnit(
          army: const [VisibleArmyTroopView(kind: 'warrior', count: 4)],
        ),
      );
      fixture.refresh();
      await tester.pumpAndSettle();
      expect(fixture.unit.army.single.count, 11);
      expect(_count(tester, 'warrior'), '4');
      expect(tester.widget<Text>(_total).data, contains('4'));
      expect(
        _button(tester, LogisticsTroopKindView.warrior).onPressed,
        isNotNull,
      );
      expect(fixture.actions, isEmpty);
    },
  );

  testWidgets('own empty and foreign undisclosed composition are distinct', (
    tester,
  ) async {
    final fixture = _ArmyPanelFixture(troops: const []);
    await fixture.pump(tester);
    expect(find.byKey(const ValueKey('army-empty')), findsOneWidget);
    expect(_total, findsNothing);
    expect(find.byKey(const ValueKey('army-undisclosed')), findsNothing);
    fixture.unit = testVisibleUnit(
      ownerPlayerId: 'foreign',
      army: const [VisibleArmyTroopView(kind: 'warrior', count: 999)],
    );
    fixture.player = _player(fixture.unit);
    fixture.objectInspection = true;
    fixture.refresh();
    await tester.pumpAndSettle();
    expect(find.byType(HexObjectInspectionContent), findsOneWidget);
    expect(find.byKey(const ValueKey('army-empty')), findsNothing);
    expect(find.byKey(const ValueKey('army-undisclosed')), findsOneWidget);
    expect(_total, findsNothing);
    expect(find.text('999'), findsNothing);
    expect(find.byType(AonwToolbarButton), findsNothing);
    expect(fixture.actions, isEmpty);
  });

  for (final blocker in [
    'loading',
    'pending',
    'readOnly',
    'rejected',
    'noLegal',
  ]) {
    testWidgets('army detach is disabled for $blocker despite positive count', (
      tester,
    ) async {
      final fixture = _ArmyPanelFixture();
      fixture.logistics = switch (blocker) {
        'loading' => fixture.logistics.copyWith(loading: true),
        'pending' => fixture.logistics.copyWith(
          inFlightAction: const DetachTroopActionView(
            unitId: 'preview-commander',
            troopKind: LogisticsTroopKindView.warrior,
          ),
        ),
        'rejected' => fixture.logistics.copyWith(
          failure: const UnitLogisticsFailureView.rejected(
            UnitLogisticsRejectionCodeView.troopNotAvailable,
          ),
        ),
        'noLegal' => fixture.logistics.copyWith(
          options: _options(fixture.player.stamp, legal: const []),
        ),
        _ => fixture.logistics,
      };
      fixture.readOnly = blocker == 'readOnly';
      await fixture.pump(tester);
      expect(_count(tester, 'warrior'), '11');
      expect(_target, findsNothing);
      expect(_button(tester, LogisticsTroopKindView.warrior).onPressed, isNull);
      if (blocker == 'readOnly') {
        expect(
          tester.widget<ArmyDetailPanel>(find.byType(ArmyDetailPanel)).onDetach,
          isNull,
        );
      } else if (blocker == 'loading' || blocker == 'pending') {
        expect(
          find.byKey(const ValueKey('army-logistics-pending')),
          findsOneWidget,
        );
        final l10n = tester.element(_total).aonwL10n;
        final key = blocker == 'pending' ? 'executing' : 'logisticsLoading';
        expect(find.text(l10n.unitActionLabel(key)), findsOneWidget);
      } else if (blocker == 'rejected') {
        expect(
          find.byKey(const ValueKey('army-logistics-error')),
          findsOneWidget,
        );
      }
      expect(fixture.actions, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  for (final changed in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    testWidgets('army detach requires current full stamp: $changed', (
      tester,
    ) async {
      final fixture = _ArmyPanelFixture();
      await fixture.pump(tester);
      expect(
        _button(tester, LogisticsTroopKindView.warrior).onPressed,
        isNotNull,
      );
      fixture.player = _player(fixture.unit, stamp: _changedStamp(changed));
      fixture.refresh();
      await tester.pumpAndSettle();
      expect(_count(tester, 'warrior'), '11');
      expect(_target, findsNothing);
      expect(_button(tester, LogisticsTroopKindView.warrior).onPressed, isNull);
      expect(fixture.actions, isEmpty);
    });
  }

  for (final identity in ['stateUnit', 'optionsUnit', 'actor']) {
    testWidgets('army actions require recipient and unit identity: $identity', (
      tester,
    ) async {
      final fixture = _ArmyPanelFixture();
      if (identity == 'stateUnit') {
        fixture.logistics = UnitLogisticsState(
          unitId: 'different-unit',
          options: fixture.logistics.options,
        );
      } else if (identity == 'optionsUnit') {
        fixture.logistics = fixture.logistics.copyWith(
          options: _options(fixture.player.stamp, unitId: 'different-unit'),
        );
      } else {
        fixture.player = _player(fixture.unit, actor: 'different-actor');
      }
      await fixture.pump(tester);
      if (identity == 'actor') {
        expect(find.byKey(const ValueKey('army-undisclosed')), findsOneWidget);
        expect(find.byType(AonwToolbarButton), findsNothing);
      } else {
        expect(
          _button(tester, LogisticsTroopKindView.warrior).onPressed,
          isNull,
        );
      }
      expect(fixture.actions, isEmpty);
    });
  }
}

String? _count(WidgetTester tester, String kind) =>
    tester.widget<Text>(find.byKey(ValueKey(('army-troop-count', kind)))).data;

AonwToolbarButton _button(WidgetTester tester, LogisticsTroopKindView kind) =>
    tester.widget<AonwToolbarButton>(
      find.byKey(
        ValueKey<(String, String, Object)>((
          'unit-logistics',
          'detachTroop',
          kind,
        )),
      ),
    );

PlayerMapView _player(
  VisibleUnitView unit, {
  SessionStampView? stamp,
  String actor = 'preview-player',
}) => PlayerMapView.preview(
  actorPlayerId: actor,
  stamp: stamp ?? testSessionStamp(),
  turn: 1,
  pendingAction: null,
  units: [unit],
);

UnitLogisticsOptionsView _options(
  SessionStampView stamp, {
  String unitId = 'preview-commander',
  List<LogisticsTroopKindView> legal = const [LogisticsTroopKindView.warrior],
}) => UnitLogisticsOptionsView(
  movementUnitsPerPoint: 2,
  merchantRouteAvailability: MerchantActionAvailabilityView.notMerchant,
  merchantTravelAvailability: MerchantActionAvailabilityView.notMerchant,
  stamp: stamp,
  unitId: unitId,
  autoExplore: null,
  merchantRouteDestinations: const [],
  merchantTravelDestinations: const [],
  detachments: [
    for (final kind in legal)
      DetachmentOptionView(troopKind: kind, destination: (col: 1, row: 0)),
  ],
);

SessionStampView _changedStamp(String field) {
  final initial = testSessionStamp();
  return SessionStampView(
    revision: field == 'revision' ? 1 : initial.revision,
    stateDigest: field == 'stateDigest' ? 'changed' : initial.stateDigest,
    mapHash: field == 'mapHash' ? 'changed' : initial.mapHash,
    rulesetHash: field == 'rulesetHash' ? 'changed' : initial.rulesetHash,
  );
}

final class _ArmyPanelFixture {
  _ArmyPanelFixture({
    List<VisibleArmyTroopView> troops = const [
      VisibleArmyTroopView(kind: 'warrior', count: 11),
    ],
  }) {
    unit = testVisibleUnit(army: troops);
    player = _player(unit);
    logistics = UnitLogisticsState(
      unitId: unit.id,
      options: _options(player.stamp),
    );
  }

  late VisibleUnitView unit;
  late PlayerMapView player;
  late UnitLogisticsState logistics;
  bool readOnly = false;
  bool objectInspection = false;
  final actions = <UnitLogisticsActionView>[];
  final _revision = ValueNotifier(0);

  void refresh() => _revision.value++;

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('pl'),
    double scale = 1,
  }) async {
    addTearDown(_revision.dispose);
    final frames = SpriteFrames.createScope();
    addTearDown(frames.dispose);
    await tester.runAsync(
      () => frames.preload([
        for (final kind in [
          VisibleUnitKind.warrior,
          VisibleUnitKind.archer,
          VisibleUnitKind.settler,
        ])
          MapSpriteCatalog.idleUnitSequence(kind).frame(0),
      ]),
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: locale,
        theme: AonwTheme.dark,
        home: MediaQuery(
          data: MediaQueryData(
            disableAnimations: true,
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: ValueListenableBuilder(
                valueListenable: _revision,
                builder: (context, value, child) => objectInspection
                    ? HexObjectInspectionContent(
                        state: UnitInspectionReady(unit),
                        player: player,
                      )
                    : ArmyDetailPanel(
                        unit: unit,
                        player: player,
                        logistics: logistics,
                        enabled: true,
                        onDetach: readOnly ? null : actions.add,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}
