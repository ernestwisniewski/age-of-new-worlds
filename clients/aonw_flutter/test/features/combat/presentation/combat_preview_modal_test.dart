import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/combat/presentation/combat_preview_dialog.dart';
import 'package:aonw_flutter/features/combat/presentation/combat_preview_modal_host.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/attack_test_fixture.dart';
import '../../../support/localized_test_app.dart';
import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  for (final (width, diameter) in [
    (390.0, 88.0),
    (412.0, 98.0),
    (1440.0, 112.0),
  ]) {
    testWidgets(
      'forecast at $width uses the archive ring layout and visible HP',
      (tester) async {
        final fixture = _ModalFixture();
        await fixture.pump(tester, size: Size(width, 844));
        final attacker = find.byKey(const ValueKey('combat-attacker-ring'));
        final defender = find.byKey(const ValueKey('combat-defender-ring'));
        expect(tester.getSize(attacker), Size.square(diameter));
        expect(tester.getSize(defender), Size.square(diameter));
        expect(
          tester.getCenter(attacker).dx,
          lessThan(tester.getCenter(find.text('VS')).dx),
        );
        expect(
          tester.getCenter(defender).dx,
          greaterThan(tester.getCenter(find.text('VS')).dx),
        );
        expect(find.text('7/10'), findsOneWidget);
        expect(find.text('2/4'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Zdrowie atakującego: 7/10 HP'),
          findsOneWidget,
        );
        expect(find.text('Zadawane obrażenia: 2–5'), findsOneWidget);
        expect(find.text('Obrażenia odwetowe: 1–3'), findsOneWidget);
        expect(find.text('Polska: Dowódca → Dowódca'), findsOneWidget);
        expect(find.text('Polska'), findsOneWidget);
        expect(find.text('Obrońca'), findsOneWidget);
        expect(find.textContaining('preview-player'), findsNothing);
        expect(find.textContaining('enemy'), findsNothing);
        expect(
          find.text('Atakujący: atak 7, obrona 4, zasięg 1'),
          findsOneWidget,
        );
        final panel = find.byKey(const ValueKey('combat-preview-modal'));
        expect(tester.getSize(panel).width, width > 712 ? 680 : width - 32);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a replacement preview starts at the top after scrolling', (
    tester,
  ) async {
    final fixture = _ModalFixture();
    await fixture.pump(tester, size: const Size(667, 375), scale: 2);
    final card = find.byKey(const ValueKey('combat-forecast-card'));
    final top = tester.getTopLeft(card).dy;
    await tester.ensureVisible(find.text('Dystans: 1'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(card).dy, lessThan(top));
    fixture.value.value = (
      state: fixture.initial.copyWith(correlationId: 2),
      player: fixture.player,
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(card).dy, top);
    expect(fixture.confirms, 0);
    expect(fixture.cancels, 0);
  });

  testWidgets(
    'short screens can scroll to both city choices and confirmation',
    (tester) async {
      final fixture = _ModalFixture(city: true);
      await fixture.pump(tester, size: const Size(390, 240), scale: 2);
      final destroy = find.text('Zniszcz miasto');
      await tester.ensureVisible(destroy);
      await tester.pumpAndSettle();
      await tester.tap(destroy);
      await tester.pumpAndSettle();
      expect(fixture.choices, [CityConquestActionView.destroy]);
      expect(fixture.confirms, 0);
      final confirm = find.byKey(const ValueKey('confirm-combat-preview'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(fixture.confirms, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a disabled forecast also disables the city decision', (
    tester,
  ) async {
    final fixture = _ModalFixture(city: true);
    await fixture.pump(tester, enabled: false);
    final destroy = find.text('Zniszcz miasto');
    await tester.ensureVisible(destroy);
    await tester.pumpAndSettle();
    await tester.tap(destroy);
    expect(fixture.choices, isEmpty);
    expect(
      tester
          .widget<TextButton>(
            find.byKey(const ValueKey('confirm-combat-preview')),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const ValueKey('close-combat-preview')));
    await tester.pumpAndSettle();
    expect(fixture.cancels, 1);
    expect(fixture.confirms, 0);
  });

  testWidgets(
    'undisclosed current health stays unknown and no retaliation is localized',
    (tester) async {
      final fixture = _ModalFixture(knownHealth: false);
      final original = fixture.initial.preview!;
      final ranged = CombatPreviewView(
        stamp: original.stamp,
        attackerUnitId: original.attackerUnitId,
        defenderCoordinate: original.defenderCoordinate,
        target: original.target,
        distance: original.distance,
        attacker: original.attacker,
        defender: original.defender,
        outgoingDamageMin: original.outgoingDamageMin,
        outgoingDamageMax: original.outgoingDamageMax,
        retaliationDamageMin: null,
        retaliationDamageMax: null,
      );
      fixture.value.value = (
        state: fixture.initial.copyWith(preview: ranged),
        player: fixture.player,
      );
      await fixture.pump(tester, size: const Size(320, 568), scale: 2);
      expect(find.text('—/10'), findsOneWidget);
      expect(find.text('—/4'), findsOneWidget);
      final attacker = find.byKey(const ValueKey('combat-attacker-ring'));
      final defender = find.byKey(const ValueKey('combat-defender-ring'));
      expect(
        tester.getTopLeft(defender).dy,
        greaterThan(tester.getBottomLeft(attacker).dy),
      );
      expect(tester.getSize(attacker), const Size.square(88));
      expect(find.text('Obrażenia odwetowe: Brak'), findsOneWidget);
      expect(find.textContaining('null'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(667, 375),
    const Size(1440, 900),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('city forecast and choices fit $size PL $scale', (
        tester,
      ) async {
        final fixture = _ModalFixture(city: true);
        await fixture.pump(tester, size: size, scale: scale);
        expect(find.textContaining('defender-city'), findsNothing);
        expect(find.text('Preview City'), findsOneWidget);
        expect(find.text('Przejmij miasto'), findsOneWidget);
        expect(find.text('PRZEJMIJ MIASTO'), findsOneWidget);
        expect(find.text('ANULUJ'), findsOneWidget);
        expect(find.text('Zniszcz miasto'), findsOneWidget);
        final destroy = find.text('Zniszcz miasto');
        await tester.ensureVisible(destroy);
        await tester.pumpAndSettle();
        await tester.tap(destroy);
        expect(fixture.choices, [CityConquestActionView.destroy]);
        expect(fixture.confirms, 0);
        await tester.pumpAndSettle();
        expect(find.text('ZNISZCZ MIASTO'), findsOneWidget);
        expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
        final confirm = find.byKey(const ValueKey('confirm-combat-preview'));
        await tester.ensureVisible(confirm);
        await tester.pumpAndSettle();
        expect(confirm.hitTestable(), findsOneWidget);
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(fixture.confirms, 1);
        expect(
          find.byKey(const ValueKey('combat-preview-modal')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Escape and gamepad cancel use the same modal without commands', (
    tester,
  ) async {
    final fixture = _ModalFixture();
    await fixture.pump(tester);
    expect(fixture.navigation.hasModal, isTrue);
    expect(fixture.navigation.allowsTurnNavigation, isFalse);
    expect(fixture.navigation.handleCommand(MapInputCommand.cancel), isTrue);
    await tester.pumpAndSettle();
    expect(fixture.cancels, 1);
    expect(fixture.confirms, 0);
    expect(find.byKey(const ValueKey('combat-preview-modal')), findsNothing);
    fixture.value.value = (
      state: fixture.initial.copyWith(correlationId: 2),
      player: fixture.player,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('close-combat-preview')));
    await tester.pumpAndSettle();
    fixture.value.value = (
      state: fixture.initial.copyWith(correlationId: 3),
      player: fixture.player,
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(fixture.cancels, 3);
    expect(fixture.confirms, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'all stamp changes hide the preview and invalidate a captured button',
    (tester) async {
      final fixture = _ModalFixture();
      await fixture.pump(tester);
      final button = tester.widget<TextButton>(
        find.byKey(const ValueKey('confirm-combat-preview')),
      );
      final stamp = fixture.player.stamp;
      for (final changed in [
        testSessionStamp(revision: 1),
        testSessionStamp(stateDigest: 'other'),
        SessionStampView(
          revision: stamp.revision,
          stateDigest: stamp.stateDigest,
          mapHash: 'other-map',
          rulesetHash: stamp.rulesetHash,
        ),
        SessionStampView(
          revision: stamp.revision,
          stateDigest: stamp.stateDigest,
          mapHash: stamp.mapHash,
          rulesetHash: 'other-rules',
        ),
      ]) {
        fixture.value.value = (
          state: fixture.initial,
          player: targetFeedbackPlayer(fixture.player, stamp: changed),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('combat-preview-modal')),
          findsNothing,
        );
        button.onPressed!();
        expect(fixture.confirms, 0);
      }
    },
  );

  testWidgets(
    'another defender on the same coordinate cannot keep the modal open',
    (tester) async {
      final fixture = _ModalFixture();
      await fixture.pump(tester);
      final changed = testMapScene(
        units: [
          testVisibleUnit(),
          testVisibleUnit(
            id: 'replacement',
            ownerPlayerId: 'enemy',
            coordinate: (col: 1, row: 0),
          ),
        ],
      );
      fixture.value.value = (state: fixture.initial, player: changed.player);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('combat-preview-modal')), findsNothing);
      expect(fixture.confirms, 0);
    },
  );

  testWidgets(
    'outside tap does not close and captured confirm cannot dispatch twice',
    (tester) async {
      final fixture = _ModalFixture();
      await fixture.pump(tester, size: const Size(1440, 900));
      await tester.tapAt(const Offset(10, 10));
      expect(
        find.byKey(const ValueKey('combat-preview-modal')),
        findsOneWidget,
      );
      final button = tester.widget<TextButton>(
        find.byKey(const ValueKey('confirm-combat-preview')),
      );
      button.onPressed!();
      button.onPressed!();
      await tester.pumpAndSettle();
      expect(fixture.confirms, 1);
      expect(fixture.cancels, 0);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('captured confirmation belongs to its original preview', (
    tester,
  ) async {
    final fixture = _ModalFixture();
    await fixture.pump(tester);
    final oldConfirm = tester
        .widget<TextButton>(
          find.byKey(const ValueKey('confirm-combat-preview')),
        )
        .onPressed!;
    fixture.value.value = (
      state: fixture.initial.copyWith(correlationId: 2),
      player: fixture.player,
    );
    await tester.pumpAndSettle();
    oldConfirm();
    expect(fixture.confirms, 0);
    await tester.tap(find.byKey(const ValueKey('confirm-combat-preview')));
    await tester.pumpAndSettle();
    expect(fixture.confirms, 1);
  });
  for (final accepted in [false, true]) {
    testWidgets(
      'new session with identical preview resets ${accepted ? 'accepted' : 'active'} modal',
      (tester) async {
        final fixture = _ModalFixture(city: true);
        await fixture.pump(tester);
        final previous = tester.widget<CombatPreviewDialog>(
          find.byType(CombatPreviewDialog),
        );
        if (accepted) {
          previous.onConfirm();
          await tester.pumpAndSettle();
          expect(fixture.confirms, 1);
          expect(
            find.byKey(const ValueKey('combat-preview-modal')),
            findsNothing,
          );
        }
        fixture.scope = Object();
        fixture.value.value = (
          state: fixture.initial.copyWith(),
          player: fixture.player,
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('combat-preview-modal')),
          findsOneWidget,
        );
        previous.onConfirm();
        previous.onCancel();
        previous.onCityConquestAction(CityConquestActionView.destroy);
        expect(fixture.confirms, accepted ? 1 : 0);
        expect(fixture.cancels, 0);
        expect(fixture.choices, isEmpty);
        await tester.tap(find.byKey(const ValueKey('confirm-combat-preview')));
        await tester.pumpAndSettle();
        expect(fixture.confirms, accepted ? 2 : 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

final class _ModalFixture {
  _ModalFixture({bool city = false, bool knownHealth = true}) {
    player = testMapScene(
      units: [
        testVisibleUnit(
          hitPoints: knownHealth ? 7 : null,
          maximumHitPoints: knownHealth ? 10 : null,
        ),
        if (!city)
          testVisibleUnit(
            id: 'defender',
            hitPoints: knownHealth ? 2 : null,
            maximumHitPoints: knownHealth ? 4 : null,
            ownerPlayerId: 'enemy',
            coordinate: (col: 1, row: 0),
          ),
      ],
      cities: [
        if (city)
          testCityView(
            id: 'defender-city',
            ownerPlayerId: 'enemy',
            center: (col: 1, row: 0),
            owned: false,
          ),
      ],
    ).player;
    initial = CombatState(
      attackerUnitId: 'preview-commander',
      defenderCoordinate: (col: 1, row: 0),
      correlationId: 1,
      preview: attackTestPreview(
        kind: city ? CombatTargetKindView.city : CombatTargetKindView.unit,
        targetId: city ? 'defender-city' : 'defender',
      ),
    );
    value = ValueNotifier((state: initial, player: player));
    navigation = MapGamepadNavigation(onOwnerChanged: () {}, returnToMap: () {})
      ..setAvailable(true);
  }

  late final PlayerMapView player;
  late final CombatState initial;
  late final ValueNotifier<({CombatState state, PlayerMapView player})> value;
  late final MapGamepadNavigation navigation;
  var confirms = 0;
  var cancels = 0;
  final choices = <CityConquestActionView>[];
  Object scope = Object();

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    bool enabled = true,
  }) async {
    addTearDown(value.dispose);
    addTearDown(navigation.dispose);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('pl'),
        theme: AonwTheme.dark,
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: MapGamepadNavigationScope(
              navigation: navigation,
              child: Scaffold(
                body:
                    ValueListenableBuilder<
                      ({CombatState state, PlayerMapView player})
                    >(
                      valueListenable: value,
                      builder: (context, data, _) => CombatPreviewModalHost(
                        key: ValueKey(scope),
                        state: data.state,
                        player: data.player,
                        enabled: enabled,
                        canCancel: true,
                        onConfirm: () => confirms++,
                        onCancel: () => cancels++,
                        onCityConquestAction: (choice) {
                          choices.add(choice);
                          value.value = (
                            state: data.state.copyWith(
                              cityConquestAction: choice,
                            ),
                            player: data.player,
                          );
                        },
                        child: const SizedBox.expand(),
                      ),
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
