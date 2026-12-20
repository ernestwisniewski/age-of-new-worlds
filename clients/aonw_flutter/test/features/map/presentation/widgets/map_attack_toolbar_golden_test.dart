import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_attack_toolbar_fixture.dart';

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
  testWidgets('available attacks use the archived command badge geometry', (
    tester,
  ) async {
    final fixture = AttackToolbarFixture();
    await fixture.pump(tester);
    final attack = find.byKey(const ValueKey('unit-attack-targeting'));
    final count = find.descendant(of: attack, matching: find.text('1'));
    final button = tester.getRect(attack);
    // A single tabular Lato digit and the original padding extend beyond
    // the 48 px action. Measure the complete badge, including the overhang.
    final badge = find
        .ancestor(of: count, matching: find.byType(DecoratedBox))
        .first;
    expect(
      tester.getRect(badge).shift(-button.topLeft),
      rectMoreOrLessEquals(
        const Rect.fromLTWH(35.25, -3.3, 16.05, 18),
        epsilon: 0.01,
      ),
    );
  });

  for (final sample in [
    (
      name: 'targeting_phone_pl_200',
      size: const Size(390, 844),
      preview: false,
      scale: 2.0,
    ),
    (
      name: 'preview_landscape_pl_200',
      size: const Size(667, 375),
      preview: true,
      scale: 2.0,
    ),
    (
      name: 'preview_phone_pl',
      size: const Size(390, 844),
      preview: true,
      scale: 1.0,
    ),
  ]) {
    testWidgets('attack dock and forecast ${sample.name}', (tester) async {
      final fixture = AttackToolbarFixture();
      await fixture.pump(tester, size: sample.size, scale: sample.scale);
      if (sample.preview) {
        await fixture.preview(tester);
      } else {
        await fixture.start(tester);
      }
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('attack-toolbar-golden')),
        matchesGoldenFile('goldens/attack_${sample.name}.png'),
      );
    });
  }
}
