import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_choice_card.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'production_banner_fixture.dart';
import 'production_catalog_fixture.dart';
import 'production_search_fixture.dart';

final _filter = find.byKey(const ValueKey('production-buildable-only'));
final _reset = find.byKey(const ValueKey('production-show-all-buildings'));
final _search = find.byKey(const ValueKey('production-search'));
Finder _card(String name) => find.widgetWithText(ProductionChoiceCard, name);

void main() {
  testWidgets('keyboard filtering restores the chosen order and open groups', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Both buildings have equal scores. In Polish, Port precedes Spichlerz
    // alphabetically but only Spichlerz can be started immediately.
    await tester.pumpWidget(searchApp(locale: 'pl'));
    expect(
      tester.getTopLeft(_card('Spichlerz')).dy,
      lessThan(tester.getTopLeft(_card('Port')).dy),
    );
    await tester.tap(find.byKey(const ValueKey('production-building-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sort-science')).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Przyszłe budynki'));
    await tester.pumpAndSettle();
    expect(_card('Warsztat'), findsOneWidget);
    final filterText = find.text('Do budowy (1)');
    Focus.of(tester.element(filterText)).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(_filter),
      isSemantics(
        isButton: true,
        isToggled: true,
        hasToggledState: true,
        hasTapAction: true,
        label: 'Do budowy (1)',
      ),
    );
    expect(_card('Port'), findsNothing);
    expect(_card('Warsztat'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_card('Warsztat'), findsOneWidget);
    expect(
      tester.getTopLeft(_card('Port')).dy,
      lessThan(tester.getTopLeft(_card('Spichlerz')).dy),
    );
  });

  testWidgets('recommendations put actionable choices before blocked ones', (
    tester,
  ) async {
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(
      bannerApp(options: catalogOptions(), modal: true, onAction: actions.add),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(_card('Granary')).dy,
      lessThan(tester.getTopLeft(_card('Port')).dy),
    );
    expect(find.text('Buildable now (1)'), findsOneWidget);
    expect(tester.getSize(_filter).height, greaterThanOrEqualTo(48));
    await tester.tap(_filter);
    await tester.pumpAndSettle();
    expect(_card('Port'), findsNothing);
    expect(find.text('Future buildings'), findsNothing);
    expect(find.text('Completed buildings'), findsNothing);
    await tester.tap(find.byTooltip('Details: Granary'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('close-production-details')));
    await tester.pumpAndSettle();
    expect(_card('Port'), findsNothing);
    expect(actions, isEmpty);
    await tester.tap(find.text('Granary'));
    expect((actions.single as StartBuildingActionView).building, 'granary');
  });

  testWidgets('zero filtered matches keep search and expose the lock reason', (
    tester,
  ) async {
    await tester.pumpWidget(searchApp());
    await tester.tap(_filter);
    await tester.pumpAndSettle();
    expect(_card('Warrior'), findsOneWidget);
    await tester.enterText(_search, 'Workshop');
    await tester.pumpAndSettle();
    expect(find.text('Buildable now (0)'), findsOneWidget);
    expect(_card('Workshop'), findsNothing);
    await tester.tap(_reset);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(_search).controller!.text, 'Workshop');
    expect(find.text('requires Craftsmanship'), findsOneWidget);
    expect(find.byTooltip('Details: Workshop'), findsOneWidget);
    expect(_card('Granary'), findsNothing);
    expect(
      tester.widget<ProductionChoiceCard>(_card('Workshop')).onProduce,
      isNull,
    );
  });

  testWidgets(
    'the filter survives reload and never restarts the active target',
    (tester) async {
      await tester.pumpWidget(searchApp());
      await tester.tap(_filter);
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        searchApp(state: const ProductionState.loading('preview-city')),
      );
      await tester.pumpWidget(searchApp(options: bannerOptions()));
      await tester.pumpAndSettle();
      expect(find.text('Buildable now (0)'), findsOneWidget);
      expect(_card('Workshop'), findsNothing);
      expect(_reset, findsOneWidget);
      await tester.pumpWidget(
        searchApp(options: searchOptions(cityId: 'athens')),
      );
      await tester.pumpAndSettle();
      expect(_reset, findsNothing);
      expect(_card('Port'), findsOneWidget);
      expect(_card('Granary'), findsOneWidget);
    },
  );

  testWidgets('a read-only catalog still permits filtering and inspection', (
    tester,
  ) async {
    await tester.pumpWidget(
      bannerApp(options: catalogOptions(), modal: true, enabled: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(_filter);
    await tester.pumpAndSettle();
    final granary = tester.widget<ProductionChoiceCard>(_card('Granary'));
    expect(granary.onProduce, isNull);
    expect(granary.onDetails, isNotNull);
  });

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('$locale buildable filter fits 320px at 200%', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(searchApp(locale: locale.languageCode, scale: 2));
      await tester.pumpAndSettle();
      final l10n = lookupAonwLocalizations(locale);
      expect(find.text(l10n.productionBuildableNow(1)), findsOneWidget);
      await tester.ensureVisible(_filter);
      await tester.tap(_filter);
      await tester.pumpAndSettle();
      expect(_card(l10n.cityContentName('port')), findsNothing);
      await tester.enterText(_search, l10n.cityContentName('workshop'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(_reset);
      await tester.pumpAndSettle();
      expect(_reset.hitTestable(), findsOneWidget);
      await tester.tap(_reset);
      await tester.pumpAndSettle();
      expect(_card(l10n.cityContentName('workshop')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
