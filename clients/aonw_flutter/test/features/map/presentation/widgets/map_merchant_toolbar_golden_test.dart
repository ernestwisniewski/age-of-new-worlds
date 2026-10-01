import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_toolbar_fixture.dart';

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
      name: 'idle_phone_pl_100',
      size: const Size(390, 844),
      mode: null,
      inset: 24.0,
      scale: 1.0,
    ),
    (
      name: 'route_phone_pl_200',
      size: const Size(390, 844),
      mode: MerchantSelectionMode.tradeRoute,
      inset: 24.0,
      scale: 2.0,
    ),
    (
      name: 'travel_landscape_pl_200',
      size: const Size(667, 375),
      mode: MerchantSelectionMode.travelToCity,
      inset: 24.0,
      scale: 2.0,
    ),
    (
      name: 'route_desktop_pl_200',
      size: const Size(1440, 900),
      mode: MerchantSelectionMode.tradeRoute,
      inset: 0.0,
      scale: 2.0,
    ),
  ]) {
    testWidgets('historical merchant dock ${sample.name}', (tester) async {
      tester.view.padding = FakeViewPadding(bottom: sample.inset);
      addTearDown(tester.view.resetPadding);
      final fixture = MerchantToolbarFixture();
      await fixture.pump(tester, size: sample.size, scale: sample.scale);
      if (sample.mode case final mode?) {
        await fixture.open(tester, mode);
      }
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('merchant-toolbar-golden')),
        matchesGoldenFile('goldens/merchant_${sample.name}.png'),
      );
    });
  }
}
