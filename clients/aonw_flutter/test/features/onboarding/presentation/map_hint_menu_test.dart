import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_notice_host.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/onboarding/presentation/map_hint_menu.dart';
import 'package:aonw_flutter/features/research/presentation/research_discovery_overlay.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import '../../diplomacy/presentation/diplomacy_fixture.dart';
import '../../research/discovery_fixture.dart';

final _button = find.byKey(const ValueKey('open-map-hints'));
final _panel = find.byKey(const ValueKey('map-hint-panel'));
Finder _item(String id) => find.byKey(ValueKey(('map-hint', id)));

void main() {
  late ClientSettingsController settings;
  late MapGamepadNavigation navigation;
  var tutorials = 0;
  setUp(() async {
    tutorials = 0;
    settings = ClientSettingsController.ephemeral();
    await settings.load();
    navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    );
  });
  tearDown(() {
    navigation.dispose();
    settings.dispose();
  });

  Widget app({
    String locale = 'en',
    double scale = 1,
    MapHintMode? mode = MapHintMode.movement,
    Widget Function(Widget menu)? wrap,
  }) {
    final menu = MapHintMenu(
      settings: settings,
      mode: mode,
      onTutorial: () => tutorials++,
    );
    return LocalizedTestApp(
      theme: AonwTheme.dark,
      locale: Locale(locale),
      home: Scaffold(
        body: MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: AonwHudFrame(
            hasMenu: true,
            hasGuide: true,
            hasHintMenu: true,
            child: MapGamepadNavigationScope(
              navigation: navigation,
              child: Stack(children: [if (wrap == null) menu else wrap(menu)]),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'count minimized hints only and follow the current targeting mode',
    (tester) async {
      String? count() => tester.widget<AonwHudIconButton>(_button).badgeLabel;
      await tester.pumpWidget(app(mode: null));
      expect(count(), isNull);
      await _tap(tester, _button);
      expect(_item('tutorial'), findsOneWidget);
      expect(_item('automation'), findsOneWidget);
      expect(_item('mode'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(mode: null));
      expect(count(), isNull);
      for (final (mode, body) in [
        (MapHintMode.movement, 'confirm the route'),
        (MapHintMode.attack, 'highlighted enemy'),
        (MapHintMode.forecast, 'confirm the attack'),
        (MapHintMode.workedHexes, 'highlighted controlled hex'),
        (MapHintMode.expansion, 'highlighted expansion hex'),
        (MapHintMode.tradeRoute, 'returns to the starting city'),
        (MapHintMode.travelToCity, 'journey ends at its city center'),
        (MapHintMode.workerImprovement, 'worker panel'),
      ]) {
        await tester.pumpWidget(app(mode: mode));
        expect(count(), isNull);
        await _tap(tester, _button);
        await _tap(tester, _item('mode'));
        expect(find.textContaining(body), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_panel, findsNothing);
      }
      expect(tutorials, 0);
    },
  );

  testWidgets('hints capture input, dismiss and reopen the tutorial', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app());
    expect(tester.getTopLeft(_button), const Offset(12, 268));
    expect(tester.widget<AonwHudIconButton>(_button).badgeLabel, isNull);
    await _tap(tester, _button);
    expect(tester.getTopLeft(_panel), const Offset(68, 76));
    expect(tester.getSize(_panel).width, 286);
    expect(navigation.hasOpenPanel, isTrue);
    expect(
      navigation.handleFrame(const MapGamepadFrame(cancelPressed: true)),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(navigation.hasOpenPanel, isFalse);
    await _tap(tester, _button);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    await _tap(tester, _button);
    await tester.tapAt(const Offset(15, 420));
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(tutorials, 0);
    await _tap(tester, _button);
    await _tap(tester, _item('tutorial'));
    expect(tutorials, 1);
    expect(_panel, findsNothing);
  });

  testWidgets(
    'only explicit automation toggle changes settings in all locales',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(667, 375);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      const key = ValueKey('toggle-automatic-end-turn');
      for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
        final original = settings.settings;
        await tester.pumpWidget(app(locale: language, scale: 2));
        await tester.pumpAndSettle();
        await _tap(tester, _button);
        await _tap(tester, _item('automation'));
        expect(settings.settings, same(original));
        await _tap(tester, find.byKey(key));
        expect(
          settings.settings.automation.endTurn,
          !original.automation.endTurn,
        );
        expect(
          settings.settings.automation.advanceActions,
          original.automation.advanceActions,
        );
        expect(_panel, findsNothing);
        expect(tester.takeException(), isNull);
      }
      expect(tutorials, 0);
    },
  );

  testWidgets(
    'restored hints use the map slot and minimize without a command',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      settings.update(settings.settings.copyWith(reducedMotion: true));
      final original = settings.settings;
      await tester.pumpWidget(app(locale: 'pl'));
      for (final item in ['mode', 'automation']) {
        await _tap(tester, _button);
        await tester.tap(_item(item));
        await tester.pump();
        expect(tester.getTopLeft(_panel), const Offset(66, 140));
        expect(tester.getSize(_panel).width, 312);
        await _tap(tester, find.byKey(const ValueKey('minimize-map-hint')));
        expect(_panel, findsNothing);
        expect(settings.settings, same(original));
      }
      expect(tutorials, 0);
    },
  );

  testWidgets('a minimized research discovery restores without a second copy', (
    tester,
  ) async {
    final session = Object();
    Widget render(PlayerMapView player) => app(
      wrap: (menu) => ResearchDiscoveryOverlay(
        player: player,
        session: session,
        guide: menu,
      ),
    );
    await tester.pumpWidget(render(discoveryPlayer()));
    await tester.pumpWidget(
      render(discoveryPlayer(revision: 1, discoveries: [firstDiscovery])),
    );
    await tester.pumpAndSettle();
    await _tap(
      tester,
      find.byKey(const ValueKey('minimize-research-discovery')),
    );
    expect(
      find.byKey(const ValueKey('restore-research-discovery')),
      findsNothing,
    );
    expect(tester.widget<AonwHudIconButton>(_button).badgeLabel, '1');
    await _tap(tester, _button);
    expect(find.text('Science'), findsOneWidget);
    await _tap(tester, _item('discovery'));
    expect(
      find.byKey(const ValueKey('research-discovery-panel')),
      findsOneWidget,
    );
    expect(_panel, findsNothing);
    expect(tester.widget<AonwHudIconButton>(_button).badgeLabel, isNull);
  });

  testWidgets('minimized diplomacy restores the request without replying', (
    tester,
  ) async {
    final player = PlayerMapView.preview(
      actorPlayerId: 'player-1',
      stamp: testSessionStamp(),
      turn: 7,
      pendingAction: null,
      units: [],
      diplomacy: testDiplomacyView(),
    );
    final session = Object();
    await tester.pumpWidget(
      app(
        wrap: (menu) => DiplomacyNoticeHost(
          player: player,
          session: session,
          enabled: true,
          blocked: false,
          state: const DiplomacyState(),
          onAction: (_) => fail('Unexpected response'),
          child: Stack(children: [menu]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final minimize = find.byKey(const ValueKey('minimize-diplomacy-notice'));
    await _tap(tester, minimize);
    expect(
      find.byKey(const ValueKey('restore-diplomacy-notice')),
      findsNothing,
    );
    expect(tester.widget<AonwHudIconButton>(_button).badgeLabel, '1');
    await _tap(tester, _button);
    expect(find.text('Diplomacy'), findsOneWidget);
    expect(find.text('Expires on turn 8 (1 turn)'), findsOneWidget);
    await _tap(tester, _item('diplomacy'));
    expect(minimize, findsOneWidget);
    expect(_panel, findsNothing);
    expect(tester.widget<AonwHudIconButton>(_button).badgeLabel, isNull);
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
