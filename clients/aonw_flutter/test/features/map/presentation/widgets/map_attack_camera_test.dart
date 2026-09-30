import 'dart:async';

import 'package:aonw_flutter/features/combat/application/combat_session_port.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/application/client_settings_store.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/attack_test_fixture.dart';
import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../../support/test_map_input_source.dart';

void main() {
  testWidgets('accepted attack preview recenters once before the modal opens', (
    tester,
  ) async {
    final h = _Harness();
    await h.mount(tester);
    h.game.mapCamera.centerOnHex((col: 0, row: 0));
    final attackerCenter = h.center;
    h.panFar();
    final farCenter = h.center;
    expect(farCenter, isNot(attackerCenter));
    await h.startPreview(tester);
    expect(h.center, farCenter);
    expect(find.byKey(const ValueKey('combat-preview-modal')), findsNothing);
    h.session.reply.complete(h.preview);
    await tester.pumpAndSettle();
    expect(h.center, attackerCenter);
    expect(find.byKey(const ValueKey('combat-preview-modal')), findsOneWidget);
    h.panFar();
    h.controller.setCityConquestAction(CityConquestActionView.destroy);
    await tester.pumpAndSettle();
    expect(h.center, farCenter);
    h.controller.setCityConquestAction(CityConquestActionView.capture);
    await tester.pumpAndSettle();
    expect(h.center, farCenter);
    expect(h.session.combatPreviewCalls, 1);
    expect(h.session.combatAttackCalls, 0);
    expect(tester.takeException(), isNull);
  });

  for (final covered in [false, true]) {
    testWidgets(
      'late ${covered ? 'covered' : 'stale'} preview does not move camera',
      (tester) async {
        final h = _Harness();
        await h.mount(tester);
        h.panFar();
        await h.startPreview(tester);
        final navigator = Navigator.of(tester.element(find.byType(MapScreen)));
        if (covered) {
          unawaited(
            navigator.push<void>(
              MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('Covered map')),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }
        h.panFar();
        final farCenter = h.center;
        h.session.reply.complete(
          covered
              ? h.preview
              : attackTestPreview(
                  stamp: testSessionStamp(revision: 1),
                  kind: CombatTargetKindView.city,
                  targetId: 'defender-city',
                ),
        );
        await tester.pumpAndSettle();
        expect(h.center, farCenter);
        if (covered) {
          navigator.pop();
          await tester.pumpAndSettle();
          expect(h.center, farCenter);
        } else {
          expect(
            find.byKey(const ValueKey('combat-preview-modal')),
            findsNothing,
          );
        }
        expect(h.session.combatAttackCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('MapScreen gamepad Back still reaches the overlay modal', (
    tester,
  ) async {
    final h = _Harness();
    await h.mount(tester);
    await h.startPreview(tester);
    h.session.reply.complete(h.preview);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('combat-preview-modal')), findsOneWidget);
    h.input.addContinuous(const MapGamepadInput(cancel: true));
    await tester.pump(const Duration(milliseconds: 100));
    h.input.addContinuous(MapGamepadInput.idle);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('combat-preview-modal')), findsNothing);
    expect(h.ready.interaction.attackTargeting, isNull);
    expect(h.ready.interaction.selectedUnitId, 'preview-commander');
    expect(h.session.combatAttackCalls, 0);
    expect(tester.takeException(), isNull);
  });
}

final class _Harness {
  _Harness() {
    final scene = testMapScene(
      cols: 10,
      rows: 6,
      units: [testVisibleUnit()],
      cities: [
        testCityView(
          id: 'defender-city',
          ownerPlayerId: 'enemy',
          center: (col: 1, row: 0),
          owned: false,
        ),
      ],
    );
    final gameplay = FakeGameSession.success(
      scene,
      reachableResult: testReachableView(),
      unitActionOptionsResult: attackTestOptions(
        targets: [
          attackTestTarget(
            kind: CombatTargetKindView.city,
            id: 'defender-city',
          ),
        ],
      ),
    );
    session = _DelayedCombatSession(gameplay);
    controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(gameplay, combat: session),
    );
  }
  late final _DelayedCombatSession session;
  late final MapPresentationController controller;
  final game = AonwFlameGame();
  final routes = RouteObserver<ModalRoute<void>>();
  final input = TestMapInputSource();
  final settings = ClientSettingsController(store: _Settings());
  final preview = attackTestPreview(
    kind: CombatTargetKindView.city,
    targetId: 'defender-city',
  );
  GameSessionReady get ready => controller.state as GameSessionReady;
  Object get center => game.mapCamera.debugTransform!.worldCenter;
  void panFar() => game.mapCamera.centerOnHex((col: 6, row: 3));

  Future<void> mount(WidgetTester tester) async {
    addTearDown(controller.dispose);
    addTearDown(input.close);
    addTearDown(settings.dispose);
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await settings.load();
    await tester.pumpWidget(
      ClientSettingsScope(
        controller: settings,
        child: LocalizedTestApp(
          navigatorObservers: [routes],
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: MapScreen(
                controller: controller,
                inputSource: input,
                flameGameFactory: () => game,
                routeObserver: routes,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.selectUnit('preview-commander');
    await tester.pumpAndSettle();
  }

  Future<void> startPreview(WidgetTester tester) async {
    controller.startAttackTargeting();
    await tester.pumpAndSettle();
    expect(ready.interaction.attackTargeting, isNotNull);
    controller.select((col: 1, row: 0));
    await tester.pump();
    expect(session.combatPreviewCalls, 1);
  }
}

final class _DelayedCombatSession implements CombatSessionPort {
  _DelayedCombatSession(this.gameplay);
  final FakeGameSession gameplay;
  final reply = Completer<CombatPreviewView>();
  int combatPreviewCalls = 0;
  int get combatAttackCalls => gameplay.combatAttackCalls;
  @override
  Future<CombatPreviewView> combatPreview({
    required int expectedRevision,
    required String attackerUnitId,
    required MapHexCoordinate defender,
  }) {
    combatPreviewCalls += 1;
    return reply.future;
  }

  @override
  Future<CombatCommandResultView> attack({
    required int expectedRevision,
    required CombatAttackView attack,
  }) => gameplay.attack(expectedRevision: expectedRevision, attack: attack);
}

final class _Settings implements ClientSettingsStore {
  @override
  Future<ClientSettings> load() async => ClientSettings.defaults.copyWith(
    automation: const ClientAutomationSettings(advanceActions: false),
  );
  @override
  Future<void> save(ClientSettings settings) async {}
}
