import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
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
  for (final size in [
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
        expect(find.text('Przejmij miasto'), findsNWidgets(2));
        expect(find.text('Zniszcz miasto'), findsOneWidget);
        final destroy = find.text('Zniszcz miasto');
        await tester.ensureVisible(destroy);
        await tester.pumpAndSettle();
        await tester.tap(destroy);
        expect(fixture.choices, [CityConquestActionView.destroy]);
        expect(fixture.confirms, 0);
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
      final button = tester.widget<AonwButton>(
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
      final button = tester.widget<AonwButton>(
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
        .widget<AonwButton>(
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
  _ModalFixture({bool city = false}) {
    player = testMapScene(
      units: [
        testVisibleUnit(),
        if (!city)
          testVisibleUnit(
            id: 'defender',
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
                        enabled: true,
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
