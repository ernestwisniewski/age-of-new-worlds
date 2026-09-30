import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_bottom_dock.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_state.dart';
import 'package:aonw_flutter/features/research/presentation/research_overlay.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/turns/read_model/pending_turn_actions_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  for (final layout in [
    (size: const Size(390, 844), scale: 1.0),
    (size: const Size(667, 375), scale: 1.0),
    (size: const Size(667, 375), scale: 2.0),
    (size: const Size(390, 844), scale: 2.0),
    (size: const Size(1440, 900), scale: 2.0),
  ]) {
    testWidgets('research leaves the turn command accessible at $layout', (
      tester,
    ) async {
      var activations = 0;
      TechnologyIdView? selected;
      final navigation = MapGamepadNavigation(
        onOwnerChanged: () {},
        returnToMap: () {},
      );
      addTearDown(navigation.dispose);
      await _pump(
        tester,
        size: layout.size,
        scale: layout.scale,
        navigation: navigation,
        onCommand: () => activations++,
        onSelect: (technology) => selected = technology,
      );
      final command = find.byKey(_commandKey);
      expect(command.hitTestable(), findsOneWidget);
      final compact =
          layout.size.height < 520 && layout.size.width > layout.size.height;
      expect(tester.getSize(command).height, greaterThanOrEqualTo(48));
      expect(
        tester.getSize(command).width,
        closeTo((compact ? 96 : 136) * layout.scale, 0.01),
      );
      expect(
        tester.getRect(find.byKey(const ValueKey('research-panel'))).bottom,
        lessThanOrEqualTo(tester.getRect(command).top),
      );
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is MapGamepadRegion &&
                widget.priority == MapGamepadPriority.panel,
          ),
          matching: command,
        ),
        findsOneWidget,
      );
      expect(navigation.allowsTurnNavigation, isTrue);
      await tester.tap(command);
      await tester.pump();
      expect(activations, 1);
      final select = find.byKey(
        const ValueKey(('select-technology', 'agriculture')),
      );
      if (find.byType(NestedScrollView).evaluate().isNotEmpty) {
        await tester.scrollUntilVisible(
          select,
          120,
          scrollable: find
              .descendant(
                of: find.byType(NestedScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
          maxScrolls: 40,
        );
      } else {
        await tester.ensureVisible(select);
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('research-options')), findsOneWidget);
      expect(select.hitTestable(), findsOneWidget);
      expect(
        tester
            .getRect(select)
            .intersect(
              tester.getRect(find.byKey(const ValueKey('research-options'))),
            )
            .intersect(
              tester.getRect(find.byKey(const ValueKey('research-panel'))),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(select);
      expect(selected, TechnologyIdView.agriculture);
      expect(command.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'gamepad activates a turn command inside the research focus scope',
    (tester) async {
      var activations = 0;
      final focus = FocusNode();
      final navigation = MapGamepadNavigation(
        onOwnerChanged: () {},
        returnToMap: () {},
      );
      addTearDown(focus.dispose);
      addTearDown(navigation.dispose);
      await _pump(
        tester,
        size: const Size(900, 900),
        scale: 1,
        navigation: navigation,
        focus: focus,
        onCommand: () => activations++,
      );
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(navigation.hasOpenPanel, isTrue);
      expect(navigation.handleCommand(MapInputCommand.activate), isTrue);
      await tester.pump();
      expect(activations, 1);
      expect(find.byKey(const ValueKey('research-options')), findsOneWidget);
    },
  );

  testWidgets('a closed research overlay does not duplicate its turn command', (
    tester,
  ) async {
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    );
    addTearDown(navigation.dispose);
    await _pump(
      tester,
      size: const Size(390, 844),
      scale: 1,
      navigation: navigation,
      open: false,
      onCommand: () {},
    );
    expect(find.byKey(_commandKey), findsNothing);
    expect(navigation.hasOpenPanel, isFalse);
    expect(navigation.allowsTurnNavigation, isFalse);
  });
}

const _commandKey = ValueKey('end-turn');
const _focusCommandKey = ValueKey('research-turn-command');

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required double scale,
  required MapGamepadNavigation navigation,
  required VoidCallback onCommand,
  ValueChanged<TechnologyIdView>? onSelect,
  FocusNode? focus,
  bool open = true,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: const Locale('pl'),
      theme: AonwTheme.dark,
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: size,
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: MapGamepadNavigationScope(
              navigation: navigation,
              child: ResearchOverlay(
                state: ResearchState(
                  requestedRevision: 0,
                  options: testResearchOptionsView(),
                ),
                selectionRequired: true,
                open: open,
                onOpenChanged: (_) {},
                onSelect: onSelect ?? (_) {},
                onRetry: () {},
                turnCommand: _turnCommand(scale, onCommand, focus),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _turnCommand(double scale, VoidCallback onCommand, FocusNode? focus) {
  if (focus != null) {
    return MapBottomDock(
      command: SizedBox(
        width: 136 * scale,
        height: 48,
        child: TextButton(
          key: _focusCommandKey,
          focusNode: focus,
          onPressed: onCommand,
          child: const Text('AKCJA'),
        ),
      ),
    );
  }
  final recipient = PlayerMapView.preview(
    actorPlayerId: 'preview-player',
    stamp: testSessionStamp(),
    turn: 8,
    pendingAction: null,
    units: const [],
  );
  return TurnPresentationOverlays(
    turn: recipient.turnView,
    turnMode: recipient.turnMode,
    action: const TurnActionState(),
    onPrimaryAction: () async => onCommand(),
    localAiTurn: const LocalAiTurnState.idle(),
    recipient: recipient,
    pendingWork: PendingTurnActionsView(
      stamp: recipient.stamp,
      actorPlayerId: recipient.actorPlayerId,
      canActivate: true,
      actions: const [PendingResearchTurnActionView()],
    ),
  );
}
