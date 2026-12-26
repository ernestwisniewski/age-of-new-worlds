import 'package:aonw_flutter/features/production/presentation/production_choice_card.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'production_banner_fixture.dart';
import 'production_catalog_fixture.dart';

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

  for (final size in [const Size(390, 844), const Size(1024, 768)]) {
    testWidgets('catalog rows and details stay independent at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final actions = <ProductionActionView>[];
      await tester.pumpWidget(
        bannerApp(
          options: catalogOptions(),
          modal: true,
          size: size,
          onAction: actions.add,
        ),
      );
      await tester.pumpAndSettle();
      final portrait = size.height > size.width;
      final panel = find.byKey(const ValueKey('production-modal'));
      expect(tester.getSize(panel).width, portrait ? 366 : 760);
      expect(tester.getSize(panel).height, closeTo(size.height * 0.82, 0.01));

      final card = find.widgetWithText(ProductionChoiceCard, 'Granary');
      final produce = find.descendant(
        of: card,
        matching: find.byType(FilledButton),
      );
      final inspect = find.byTooltip('Details: Granary');
      final estimate = find.descendant(
        of: card,
        matching: find.text('About 6 turns'),
      );
      final benefit = find.descendant(
        of: card,
        matching: find.textContaining('stabilizes city growth'),
      );
      expect(
        tester.getBottomLeft(estimate).dy,
        lessThan(tester.getTopLeft(benefit).dy),
      );
      expect(
        tester.widget<Text>(estimate).style!.fontSize,
        greaterThanOrEqualTo(14),
      );
      expect(tester.getSize(inspect).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(produce).height, greaterThanOrEqualTo(48));
      expect(tester.getCenter(inspect).dy, tester.getCenter(produce).dy);
      expect(
        tester.getRect(inspect).left,
        greaterThan(tester.getRect(find.text('Granary')).right),
      );
      await tester.tap(find.text('Port'));
      await tester.tap(inspect);
      await tester.pumpAndSettle();
      final details = find.byKey(const ValueKey('production-target-details'));
      expect(tester.getSize(details).width, portrait ? size.width : 560);
      expect(
        find.descendant(of: panel, matching: details),
        portrait ? findsNothing : findsOneWidget,
      );
      expect(produce.hitTestable(), findsNothing);
      expect(
        find.byKey(const ValueKey('close-production')).hitTestable(),
        findsNothing,
      );
      expect(actions, isEmpty);

      await tester.tap(find.byKey(const ValueKey('close-production-details')));
      await tester.pumpAndSettle();
      expect(produce.hitTestable(), findsOneWidget);
      await tester.tap(find.text('Granary'));
      expect((actions.single as StartBuildingActionView).building, 'granary');
    });
  }

  testWidgets('a locked choice names the technology at 200% in landscape', (
    tester,
  ) async {
    const size = Size(667, 375);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(
      bannerApp(
        options: catalogOptions(),
        modal: true,
        size: size,
        scale: 2,
        onAction: actions.add,
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('production-search')),
      'Workshop',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final card = find.widgetWithText(ProductionChoiceCard, 'Workshop');
    final requirement = find.descendant(
      of: card,
      matching: find.text('requires Craftsmanship'),
    );
    final catalog = find
        .descendant(
          of: find.byKey(const ValueKey('production-catalog-scroll')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(requirement, 100, scrollable: catalog);
    await tester.pumpAndSettle();
    expect(requirement.hitTestable(), findsOneWidget);
    expect(find.text('This building is unavailable.'), findsNothing);
    final produce = find.descendant(
      of: card,
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(produce).onPressed, isNull);
    final inspect = find.byTooltip('Details: Workshop');
    await tester.ensureVisible(inspect);
    await tester.pumpAndSettle();
    await tester.tap(inspect);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('production-target-details')),
      findsOneWidget,
    );
    expect(actions, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active building can be inspected without restarting it', (
    tester,
  ) async {
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(
      bannerApp(options: bannerOptions(), modal: true, onAction: actions.add),
    );
    await tester.pumpAndSettle();
    final card = find.byType(ProductionChoiceCard);
    final button = find.descendant(
      of: card,
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.tap(
      find.descendant(of: card, matching: find.text('Workshop')),
    );
    await tester.tap(find.byTooltip('Details: Workshop'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('production-target-details')),
      findsOneWidget,
    );
    expect(actions, isEmpty);
  });
}
