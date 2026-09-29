import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/production/presentation/production_choice_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/panel_ornament_images.dart';
import 'production_banner_fixture.dart';
import 'production_catalog_fixture.dart';

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      const SpriteFrameId('building.granary'),
      const SpriteFrameId('building.port'),
      const SpriteFrameId('building.workshop'),
    ]);
    for (final (family, path) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
  });

  testWidgets('Polish filtered catalog fits phone at 200 percent text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      bannerApp(options: catalogOptions(), modal: true, locale: 'pl', scale: 2),
    );
    await preloadPanelOrnaments(tester);
    await tester.enterText(
      find.byKey(const ValueKey('production-search')),
      'Warsztat',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(ProductionChoiceCard, 'Warsztat'),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.hasRunningAnimations, isFalse);
    await expectLater(
      find.byKey(const ValueKey('production-banner-golden')),
      matchesGoldenFile('goldens/production_search_phone_200.png'),
    );
  });
}
