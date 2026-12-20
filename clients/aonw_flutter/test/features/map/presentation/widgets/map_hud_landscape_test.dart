import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  for (final size in [const Size(844, 390), const Size(667, 375)]) {
    for (final locale in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
      testWidgets('every HUD action remains reachable in $locale at $size', (
        tester,
      ) async {
        var settingsOpened = 0;
        final scene = testMapScene(cols: 7, rows: 7);
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(
            FakeGameSession.success(scene),
          ),
        );
        addTearDown(controller.dispose);
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: Locale(locale),
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: size,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  textScaler: TextScaler.linear(2),
                ),
                child: MapScreen(
                  controller: controller,
                  onOpenSettings: () => settingsOpened += 1,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final safe = Rect.fromLTRB(24, 0, size.width - 24, size.height - 20);
        final rectangles = <Rect>[];
        for (final key in [
          'open-settings',
          'open-objectives',
          'open-research',
          'open-diplomacy',
          'open-empire',
          'open-activity',
          'save-game',
          'map-view-mode-toggle',
        ]) {
          final finder = find.byKey(ValueKey(key));
          final rect = tester.getRect(finder);
          expect(finder.hitTestable(), findsOneWidget, reason: '$key: $rect');
          expect(safe.contains(rect.topLeft), isTrue, reason: key);
          expect(
            rect.right <= safe.right && rect.bottom <= safe.bottom,
            isTrue,
            reason: '$key: $rect outside $safe',
          );
          expect(
            rectangles.any((other) => rect.overlaps(other)),
            isFalse,
            reason: '$key overlaps another action',
          );
          rectangles.add(rect);
        }
        await tester.tap(find.byKey(const ValueKey('open-settings')));
        expect(settingsOpened, 1);
        for (final panel in [
          'objectives',
          'research',
          'diplomacy',
          'empire',
          'activity',
        ]) {
          await tester.tap(find.byKey(ValueKey('open-$panel')));
          await tester.pumpAndSettle();
          final close = find.byKey(ValueKey('close-$panel'));
          expect(close.hitTestable(), findsOneWidget, reason: panel);
          if (panel == 'objectives') {
            final bounds = tester.getRect(
              find.byKey(const ValueKey('active-objectives-panel')),
            );
            expect(
              bounds.top,
              greaterThanOrEqualTo(
                tester
                    .getRect(find.byKey(const ValueKey('open-activity')))
                    .bottom,
              ),
            );
            expect(bounds.bottom, lessThanOrEqualTo(safe.bottom));
          }
          expect(tester.takeException(), isNull, reason: panel);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(close, findsNothing, reason: panel);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
