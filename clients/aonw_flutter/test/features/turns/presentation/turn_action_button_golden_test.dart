import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import 'turn_action_button_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  for (final sample in [
    (
      name: 'normal_pl_100',
      size: const Size(390, 600),
      scale: 1.0,
      index: 0,
      openMenu: false,
    ),
    (
      name: 'compact_pl_100',
      size: const Size(667, 375),
      scale: 1.0,
      index: 2,
      openMenu: false,
    ),
    (
      name: 'phone_pl_200',
      size: const Size(390, 844),
      scale: 2.0,
      index: 1,
      openMenu: false,
    ),
    (
      name: 'menu_pl_200',
      size: const Size(390, 844),
      scale: 2.0,
      index: 1,
      openMenu: true,
    ),
  ]) {
    testWidgets('turn action command ${sample.name}', (tester) async {
      tester.view.physicalSize = sample.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final frames = SpriteFrames.createScope();
      addTearDown(frames.dispose);
      await tester.runAsync(
        () => frames.preload([
          MapSpriteCatalog.idleUnitSequence(VisibleUnitKind.commander).frame(0),
          MapSpriteCatalog.city(testCityView()),
        ]),
      );
      await tester.pumpWidget(
        turnActionButtonTestApp(
          size: sample.size,
          scale: sample.scale,
          locale: const Locale('pl'),
          currentActionIndex: sample.index,
          onPrimary: () {},
          onSelect: (_) {},
        ),
      );
      await tester.pumpAndSettle();
      if (sample.openMenu) {
        await tester.tap(find.byKey(const ValueKey('turn-action-menu')));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('turn-action-golden')),
        matchesGoldenFile('goldens/turn_action_${sample.name}.png'),
      );
    });
  }
}
