import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_hints.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_icon.dart';
import 'package:aonw_flutter/features/onboarding/presentation/map_hint_menu.dart';
import 'package:aonw_flutter/features/settings/presentation/client_settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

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

  for (final (label, size, lang) in [
    ('phone', const Size(390, 844), 'pl'),
    ('desktop', const Size(1280, 800), 'en'),
  ]) {
    for (final page in ['menu', 'automation', 'mode']) {
      testWidgets('$label $page', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final settings = ClientSettingsController.ephemeral();
        addTearDown(settings.dispose);
        await settings.load();
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: Locale(lang),
            theme: AonwTheme.dark,
            home: RepaintBoundary(
              key: const ValueKey('app'),
              child: Scaffold(
                body: AonwHudFrame(
                  hasMenu: true,
                  hasGuide: true,
                  child: AonwHudHints(
                    entries: [
                      (
                        id: 'discovery',
                        title: 'Mining',
                        subtitle: 'Aleksandra',
                        icon: AonwToolbarIconData.science,
                        restore: () {},
                      ),
                      (
                        id: 'diplomacy',
                        title: 'Truce',
                        subtitle: 'Aleksandra',
                        icon: AonwToolbarIconData.diplomacy,
                        restore: () {},
                      ),
                    ],
                    child: Stack(
                      children: [
                        MapHintMenu(
                          settings: settings,
                          mode: MapHintMode.movement,
                          onTutorial: () {},
                          tutorialMinimized: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('open-map-hints')));
        await tester.pumpAndSettle();
        if (page != 'menu') {
          await tester.tap(find.byKey(ValueKey(('map-hint', page))));
          await tester.pumpAndSettle();
        }
        await expectLater(
          find.byKey(const ValueKey('app')),
          matchesGoldenFile('goldens/hints_${label}_$page.png'),
        );
      });
    }
  }
}
