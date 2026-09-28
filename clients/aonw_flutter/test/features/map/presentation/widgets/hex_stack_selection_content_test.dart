import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_hex_selection_palette_intent.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/hex_inspection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_target_feedback_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';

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

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'phone stack is readable and scrolls to every unit at ${scale}x',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        const coordinate = (col: 1, row: 0);
        final source = testMapScene(
          units: [
            for (var index = 0; index < 16; index += 1)
              testVisibleUnit(
                id: 'unit-$index',
                coordinate: coordinate,
                hitPoints: 10 - index % 5,
                maximumHitPoints: 10,
              ),
          ],
        );
        final scene = source.withPlayer(
          targetFeedbackPlayer(
            source.player,
            participants: const [
              MatchParticipantView(
                id: 'preview-player',
                name: 'Rzym',
                colorValue: 0xff000000,
                country: MatchParticipantCountryView.italy,
                kind: MatchParticipantKindView.human,
              ),
            ],
          ),
        );
        MapHexSelectionPaletteIntent? selected;
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: const Locale('pl'),
            theme: AonwTheme.dark,
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(
                  size: const Size(390, 844),
                  textScaler: TextScaler.linear(scale),
                ),
                child: RepaintBoundary(
                  key: const ValueKey('stack-selection-golden'),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      HexInspectionOverlay(
                        state: const HexStackInspectionReady(coordinate),
                        scene: scene,
                        anchor: (x: 30, y: 85),
                        onClose: () {},
                        onRetry: () {},
                        onSelectTarget: (value) => selected = value,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (scale == 1) {
          await expectLater(
            find.byKey(const ValueKey('stack-selection-golden')),
            matchesGoldenFile('goldens/hex_stack_selection_phone.png'),
          );
        }
        final last = find.byKey(
          const ValueKey('hex-stack-target-unit:unit-15'),
        );
        await tester.ensureVisible(last);
        await tester.tap(last);
        await tester.pumpAndSettle();
        expect(selected, isA<SelectUnitHexPaletteIntent>());
        expect((selected as SelectUnitHexPaletteIntent).unitId, 'unit-15');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
