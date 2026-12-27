import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/settings/application/client_settings.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

const _researchPriority = ('empire-priority', 'research');

void main() {
  testWidgets(
    'Empire resumes the required research choice without selecting a technology',
    (tester) async {
      final (controller, session) = await _mount(tester, true);
      GameSessionReady ready() => controller.state as GameSessionReady;
      final recipient = ready().recipient;
      await _tap(tester, 'close-research');
      expect(ready().interaction.researchFocused, isFalse);
      await _tap(tester, 'open-empire');
      await _tap(tester, _researchPriority);
      expect(ready().empireOverview, isNull);
      expect(find.byKey(const ValueKey('close-empire')), findsNothing);
      expect(
        find.byKey(const ValueKey('research-selection-required')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('research-options')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('close-technology-details')),
        findsNothing,
      );
      expect(ready().interaction.researchFocused, isTrue);
      await _tap(tester, 'return-to-empire');
      expect(find.byKey(const ValueKey(_researchPriority)), findsOneWidget);
      expect(ready().interaction.researchFocused, isFalse);
      expect(ready().recipient, same(recipient));
      expect(
        ready().recipient.pendingAction,
        isA<PendingResearchSelectionView>(),
      );
      expect(session.researchCommandCalls, 0);
      expect(session.researchCancellationCalls, 0);
      expect(session.endTurnCalls, 0);
    },
  );

  for (final requiredChoice in [false, true]) {
    testWidgets(
      'return from technology to expanded links, required=$requiredChoice',
      (tester) async {
        final (controller, session) = await _mount(tester, requiredChoice);
        if (requiredChoice) await _tap(tester, 'close-research');
        await _tap(tester, 'open-empire');
        await _tap(tester, ('empire-filter', 'stability'));
        await _tap(tester, ('empire-stability-links', 'research'));
        const link = ('empire-stability-research', 'law');
        await _tap(tester, link);
        await _tap(tester, 'return-to-empire');
        expect(find.byKey(const ValueKey(link)).hitTestable(), findsOneWidget);
        expect(find.byKey(const ValueKey('research-panel')), findsNothing);
        final ready = controller.state as GameSessionReady;
        expect(ready.interaction.researchFocused, isFalse);
        expect(session.researchCommandCalls, 0);
        expect(session.researchCancellationCalls, 0);
        expect(session.endTurnCalls, 0);
      },
    );

    testWidgets(
      'Empire inspects one technology without changing research, required=$requiredChoice',
      (tester) async {
        final (controller, session) = await _mount(tester, requiredChoice);
        GameSessionReady ready() => controller.state as GameSessionReady;
        final recipient = ready().recipient;
        final requiredLabel = find.byKey(
          const ValueKey('research-selection-required'),
        );
        if (requiredChoice) {
          expect(requiredLabel, findsOneWidget);
          await _tap(tester, 'close-research');
          expect(ready().interaction.researchFocused, isFalse);
        }

        final target = requiredChoice
            ? TechnologyIdView.civilService
            : TechnologyIdView.law;
        await _tap(tester, 'open-empire');
        expect(
          find.byKey(const ValueKey(_researchPriority)),
          requiredChoice ? findsOneWidget : findsNothing,
        );
        await _tap(tester, ('empire-filter', 'stability'));
        await _tap(tester, ('empire-stability-links', 'research'));
        await _tap(tester, ('empire-stability-research', target.name));

        expect(ready().empireOverview, isNull);
        expect(find.byKey(const ValueKey('close-empire')), findsNothing);
        expect(
          find.byKey(ValueKey(('research-detail', target.name))),
          findsOneWidget,
        );
        final choose = find.byKey(ValueKey(('select-detail', target.name)));
        expect(tester.widget<AonwButton>(choose).onPressed, isNotNull);
        expect(ready().recipient, same(recipient));
        expect(session.researchCommandCalls, 0);
        if (requiredChoice) {
          expect(ready().interaction.researchFocused, isTrue);
          expect(
            ready().recipient.pendingAction,
            isA<PendingResearchSelectionView>(),
          );
        } else {
          expect(
            ready().research.options?.activeTechnology,
            TechnologyIdView.administration,
          );
        }

        await _tap(tester, 'close-technology-details');
        await _tap(tester, 'close-research');
        expect(find.byKey(const ValueKey('research-panel')), findsNothing);
        await _tap(tester, 'open-research');
        expect(find.byKey(const ValueKey('research-options')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('close-technology-details')),
          findsNothing,
        );
        expect(requiredLabel, requiredChoice ? findsOneWidget : findsNothing);
        expect(ready().recipient, same(recipient));
        expect(session.researchCommandCalls, 0);
        expect(session.researchCancellationCalls, 0);
        expect(session.endTurnCalls, 0);
      },
    );
  }
}

Future<void> _tap<T>(WidgetTester tester, T key) async {
  final target = find.byKey(ValueKey(key));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<(MapPresentationController, FakeGameSession)> _mount(
  WidgetTester tester,
  bool requiredChoice,
) async {
  final scene = testMapScene(
    cols: 10,
    rows: 6,
    pendingAction: requiredChoice ? const PendingResearchSelectionView() : null,
  );
  final session = FakeGameSession.success(
    scene,
    researchOptionsResult: testResearchOptionsView(
      activeTechnology: requiredChoice ? null : TechnologyIdView.administration,
    ),
  );
  session.pendingTurnActionsResult = PendingTurnActionsView(
    stamp: scene.player.stamp,
    actorPlayerId: scene.player.actorPlayerId,
    canActivate: true,
    actions: [if (requiredChoice) const PendingResearchTurnActionView()],
  );
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(session),
  );
  addTearDown(controller.dispose);
  final settings = ClientSettingsController.ephemeral();
  addTearDown(settings.dispose);
  await settings.load();
  await settings.update(
    settings.settings.copyWith(
      automation: const ClientAutomationSettings(advanceActions: false),
    ),
  );
  const size = Size(1000, 800);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final game = AonwFlameGame();
  await tester.pumpWidget(
    ClientSettingsScope(
      controller: settings,
      child: LocalizedTestApp(
        home: MediaQuery(
          data: const MediaQueryData(size: size, disableAnimations: true),
          child: MapScreen(
            controller: controller,
            flameGameFactory: () => game,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (controller, session);
}
