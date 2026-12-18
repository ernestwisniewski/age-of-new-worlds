import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/presentation/research_discovery_overlay.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_scope.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/archived_golden.dart';
import '../discovery_fixture.dart';

final _minimize = find.byKey(const ValueKey('minimize-research-discovery'));
final _panel = find.byKey(const ValueKey('research-discovery-panel'));

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      const SpriteFrameId("technology.mining"),
      const SpriteFrameId("technology.agriculture"),
    ]);
    await (FontLoader('Cinzel')..addFont(
          rootBundle.load('assets/fonts/Cinzel-VariableFont_wght.ttf'),
        ))
        .load();
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  _transitionTests();
  for (final (language, size) in [
    ('pl', const Size(390, 844)),
    ('de', const Size(1024, 768)),
    ('en', const Size(1440, 900)),
  ]) {
    _archiveGolden(language, size);
    testWidgets('$language discovery is responsive with no idle frames', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final settings = ClientSettingsController.ephemeral();
      addTearDown(settings.dispose);
      final session = Object();
      await tester.pumpWidget(
        _app(discoveryPlayer(), session, settings, language: language),
      );
      await tester.pumpWidget(
        _app(
          discoveryPlayer(revision: 1, discoveries: [firstDiscovery]),
          session,
          settings,
          language: language,
        ),
      );
      await tester.pumpAndSettle();
      expect(_panel, findsOneWidget);
      await expectLater(
        find.byKey(const ValueKey('discovery-golden')),
        matchesGoldenFile('goldens/research_discovery_$language.png'),
      );
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.tap(_minimize);
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('restore-research-discovery')),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
    });
  }
  testWidgets('six languages fit a landscape phone at 200% text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    for (final language in ['pl', 'en', 'de', 'fr', 'es', 'nl']) {
      final session = Object();
      await tester.pumpWidget(
        _app(
          discoveryPlayer(),
          session,
          settings,
          language: language,
          scale: 2,
        ),
      );
      await tester.pumpWidget(
        _app(
          discoveryPlayer(revision: 1, discoveries: [firstDiscovery]),
          session,
          settings,
          language: language,
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(_minimize);
      await tester.tap(_minimize);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets(
    'gamepad owns popup and suppress persists without a research command',
    (tester) async {
      final settings = ClientSettingsController.ephemeral();
      addTearDown(settings.dispose);
      final navigation = MapGamepadNavigation(
        onOwnerChanged: () {},
        returnToMap: () {},
      );
      addTearDown(navigation.dispose);
      final session = Object();
      Widget app(PlayerMapView player) => MapGamepadNavigationScope(
        navigation: navigation,
        child: _app(player, session, settings),
      );
      await tester.pumpWidget(app(discoveryPlayer()));
      await tester.pumpWidget(
        app(discoveryPlayer(revision: 1, discoveries: [firstDiscovery])),
      );
      await tester.pumpAndSettle();
      expect(navigation.hasOpenPanel, isTrue);
      expect(find.text('resourceVisibility: Iron'), findsNothing);
      expect(find.textContaining('Iron'), findsOneWidget);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(navigation.handleCommand(MapInputCommand.cancel), isTrue);
      await tester.pumpAndSettle();
      expect(settings.settings.showResearchDiscoveries, isFalse);
      expect(_panel, findsNothing);
      expect(navigation.hasOpenPanel, isFalse);
    },
  );
}

// The reference images come from aonw c6473641's TechnologyDiscoveryDialog,
// rendered with Mining, the name "player" and the packaged Cinzel and Lato
// fonts. Keep them independent of the enlarged UI with extra unlock details.
void _archiveGolden(String language, Size size) {
  testWidgets('$language Mining dialog matches the archive at 100%', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    final session = Object();
    Widget app(PlayerMapView player) => _app(
      player,
      session,
      settings,
      language: language,
      scale: 1,
      showUnlocks: false,
    );
    await tester.pumpWidget(app(discoveryPlayer()));
    await tester.pumpWidget(
      app(discoveryPlayer(revision: 1, discoveries: [firstDiscovery])),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('discovery-golden')),
      matchesGoldenFile(
        archivedGolden('archived_research_discovery_$language.png'),
      ),
    );
  });
}

void _transitionTests() {
  testWidgets(
    'a transparent barrier blocks the map through both 150 ms fades',
    (tester) async {
      final session = Object();
      final settings = ClientSettingsController.ephemeral();
      addTearDown(settings.dispose);
      await tester.pumpWidget(_app(discoveryPlayer(), session, settings));
      await tester.pumpWidget(
        _app(
          discoveryPlayer(revision: 1, discoveries: [firstDiscovery]),
          session,
          settings,
        ),
      );
      final barrier = tester.widget<ModalBarrier>(
        find.descendant(
          of: find.byType(ResearchDiscoveryOverlay),
          matching: find.byType(ModalBarrier),
        ),
      );
      expect(barrier.color, Colors.transparent);
      expect(barrier.dismissible, isTrue);
      final fade = tester
          .widget<FadeTransition>(
            find
                .descendant(
                  of: find.byType(ResearchDiscoveryOverlay),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity;
      expect(fade.value, 0);
      await tester.pump(const Duration(milliseconds: 75));
      expect(fade.value, closeTo(Curves.easeOut.transform(0.5), 1e-4));
      await tester.pump(const Duration(milliseconds: 75));
      expect(fade.value, 1);
      expect(tester.getSize(_panel).width, 524);
      expect(find.text('Technology discovered'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tapAt(const Offset(2, 2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      expect(fade.value, closeTo(Curves.easeOut.transform(0.5), 1e-4));
      expect(_panel, findsOneWidget);
      await tester.pumpAndSettle();
      expect(_panel, findsNothing);
      expect(settings.settings.showResearchDiscoveries, isTrue);
    },
  );

  testWidgets('hands over immediately and drops any delayed suppression', (
    tester,
  ) async {
    final session = Object();
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    final event = discoveryPlayer(revision: 1, discoveries: [firstDiscovery]);
    await tester.pumpWidget(_app(discoveryPlayer(), session, settings));
    await tester.pumpWidget(_app(event, session, settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pumpWidget(_app(event, session, settings, blocked: true));
    expect(_panel, findsNothing);
    await tester.pumpAndSettle();
    expect(settings.settings.showResearchDiscoveries, isTrue);
    await tester.pumpWidget(_app(event, session, settings));
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });

  testWidgets('both motion preferences skip the opening and closing fades', (
    tester,
  ) async {
    final settings = ClientSettingsController.ephemeral();
    addTearDown(settings.dispose);
    for (final system in [true, false]) {
      final session = Object();
      await settings.update(settings.settings.copyWith(reducedMotion: !system));
      await tester.pumpWidget(
        _app(discoveryPlayer(), session, settings, disableAnimations: system),
      );
      await tester.pumpWidget(
        _app(
          discoveryPlayer(revision: 1, discoveries: [firstDiscovery]),
          session,
          settings,
          disableAnimations: system,
        ),
      );
      final fade = tester.widget<FadeTransition>(
        find
            .descendant(
              of: find.byType(ResearchDiscoveryOverlay),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, 1);
      await tester.tap(find.text('OK'));
      await tester.pump();
      expect(_panel, findsNothing);
    }
  });
}

Widget _app(
  PlayerMapView player,
  Object session,
  ClientSettingsController settings, {
  String language = 'en',
  double scale = 1.3,
  bool blocked = false,
  bool showUnlocks = true,
  bool disableAnimations = false,
}) => ClientSettingsScope(
  controller: settings,
  child: MaterialApp(
    theme: AonwTheme.dark,
    locale: Locale(language),
    localizationsDelegates: AonwLocalizations.localizationsDelegates,
    supportedLocales: AonwLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: disableAnimations,
        ),
        child: RepaintBoundary(
          key: const ValueKey('discovery-golden'),
          child: Scaffold(
            body: Stack(
              children: [
                ResearchDiscoveryOverlay(
                  player: player,
                  session: session,
                  options: showUnlocks ? discoveryOptions(player) : null,
                  blocked: blocked,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);
