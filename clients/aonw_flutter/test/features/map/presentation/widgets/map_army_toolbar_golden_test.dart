import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/hex_object_inspection_content.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import 'map_army_toolbar_fixture.dart';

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
    (name: 'full_phone_pl_100', size: const Size(390, 844), scale: 1.0),
    (name: 'full_landscape_pl_200', size: const Size(667, 375), scale: 2.0),
  ]) {
    testWidgets('historical army dock ${sample.name}', (tester) async {
      final fixture = ArmyToolbarFixture();
      await fixture.pump(tester, size: sample.size, scale: sample.scale);
      await fixture.open(tester);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('army-toolbar-golden')),
        matchesGoldenFile('goldens/army_${sample.name}.png'),
      );
    });
  }

  testWidgets('foreign army inspection is undisclosed phone PL200', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final unit = testVisibleUnit(ownerPlayerId: 'foreign');
    final player = PlayerMapView.preview(
      actorPlayerId: 'preview-player',
      stamp: testSessionStamp(),
      turn: 1,
      pendingAction: null,
      units: [unit],
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('army-inspection-golden'),
        child: LocalizedTestApp(
          locale: const Locale('pl'),
          theme: AonwTheme.dark,
          debugShowCheckedModeBanner: false,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: AonwHudSurface(
                      elevation: AonwHudElevation.floating,
                      padding: const EdgeInsets.all(12),
                      child: HexObjectInspectionContent(
                        state: UnitInspectionReady(unit),
                        player: player,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('army-undisclosed')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(const ValueKey('army-inspection-golden')),
      matchesGoldenFile('goldens/army_undisclosed_phone_pl_200.png'),
    );
  });
}
