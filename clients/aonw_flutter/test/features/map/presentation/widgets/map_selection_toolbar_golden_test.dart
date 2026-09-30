import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_selection_toolbar_fixture.dart';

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
      name: 'soldier_phone_pl_200',
      selection: ToolbarSelectionSample.soldier,
      size: const Size(390, 844),
    ),
    (
      name: 'worker_landscape_pl_200',
      selection: ToolbarSelectionSample.worker,
      size: const Size(667, 375),
    ),
    (
      name: 'city_desktop_pl_200',
      selection: ToolbarSelectionSample.city,
      size: const Size(1440, 900),
    ),
    (
      name: 'hex_phone_pl_200',
      selection: ToolbarSelectionSample.hex,
      size: const Size(390, 844),
    ),
  ]) {
    testWidgets('compact selection dock ${sample.name}', (tester) async {
      final fixture = SelectionToolbarFixture(sample.selection);
      await fixture.pump(tester, size: sample.size, locale: const Locale('pl'));
      expect(find.byKey(const ValueKey('map-selection-scroll')), findsNothing);
      expect(
        find.byKey(const ValueKey('inspect-selection')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('selection-toolbar-golden')),
        matchesGoldenFile('goldens/selection_toolbar_${sample.name}.png'),
      );
    });
  }
}
