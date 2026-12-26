import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_icon.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_selection_toolbar_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, file) in const [
      ('Cinzel', 'Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'Lato-Regular.ttf'),
    ]) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$file'))).load();
    }
  });

  testWidgets('enlarged landscape shows unit name, movement and full health', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      selectedHealth: (10, 10),
      unitName: 'Warrior',
    );
    await fixture.pump(
      tester,
      size: const Size(667, 375),
      hasMenu: true,
      locale: const Locale('pl'),
    );
    for (final key in ['map-selection-summary', 'map-selection-subtitle']) {
      final label = find.byKey(ValueKey(key));
      expect(
        tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
        isFalse,
      );
    }
    expect(find.textContaining('10/10'), findsOneWidget);
  });

  testWidgets(
    'city inspection keeps the city selected without issuing an order',
    (tester) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.city);
      await fixture.pump(tester, size: const Size(667, 375), hasMenu: true);
      final selected = fixture.ready.interaction;
      await tester.tap(
        find.byKey(const ValueKey(('map-selection-context-token', 0))),
      );
      await tester.pumpAndSettle();
      expect(fixture.ready.inspection, isA<HexInspectionReady>());
      expect(fixture.ready.interaction, same(selected));
      expect(fixture.session.cityCommandCalls, 0);
      expect(fixture.session.productionCommandCalls, 0);
    },
  );

  for (final (size, scale) in const [
    (Size(320, 568), 2.0),
    (Size(390, 844), 1.0),
    (Size(568, 320), 1.5),
    (Size(568, 320), 2.0),
    (Size(667, 375), 1.0),
    (Size(667, 375), 2.0),
    (Size(1440, 900), 1.0),
  ]) {
    for (final sample in ToolbarSelectionSample.values) {
      testWidgets('live $sample inspection targets at $size and ${scale}x', (
        tester,
      ) async {
        final fixture = SelectionToolbarFixture(sample);
        await fixture.pump(
          tester,
          hasMenu: true,
          locale: const Locale('pl'),
          textScale: scale,
          size: size,
        );
        final toggle = find.byKey(const ValueKey('toggle-selection-details'));
        final title = find.byKey(const ValueKey('map-selection-summary'));
        final l10n = tester.element(title).aonwL10n;
        final hit = tester.getRect(toggle);
        expect(hit.width, greaterThanOrEqualTo(AonwSizes.minimumInteractive));
        expect(hit.height, greaterThanOrEqualTo(AonwSizes.minimumInteractive));
        expect(toggle.hitTestable(), findsOneWidget);
        expect(
          tester.widget<Text>(title).style?.color,
          AonwMapStyle.title.color,
        );
        final icons = switch (sample) {
          ToolbarSelectionSample.city => [AonwToolbarIconData.info],
          ToolbarSelectionSample.hex => [AonwToolbarIconData.terrain],
          _ => [AonwToolbarIconData.info, AonwToolbarIconData.terrain],
        };
        final targets = [hit];
        for (final (index, icon) in icons.indexed) {
          final token = find.byKey(
            ValueKey(('map-selection-context-token', index)),
          );
          final rect = tester.getRect(token);
          expect(
            rect.shortestSide,
            greaterThanOrEqualTo(AonwSizes.minimumInteractive),
          );
          expect(targets.any(rect.overlaps), isFalse);
          targets.add(rect);
          expect(token.hitTestable(), findsOneWidget);
          final glyph = find.descendant(
            of: token,
            matching: find.byType(AonwToolbarIcon),
          );
          expect(tester.widget<AonwToolbarIcon>(glyph).icon, icon);
          final tooltip = find.descendant(
            of: token,
            matching: find.byType(Tooltip),
          );
          final label = tester.widget<Tooltip>(tooltip).message!;
          expect(label, isNotEmpty);
          expect(tester.getSemantics(token).label, label);
          if (sample == ToolbarSelectionSample.hex) {
            expect(label, l10n.tileDetails);
            expect(
              find.descendant(of: token, matching: find.text(label)),
              findsOneWidget,
            );
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
