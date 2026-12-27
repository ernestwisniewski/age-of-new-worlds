import 'package:aonw_flutter/features/production/application/production_state.dart';
import 'package:aonw_flutter/features/production/presentation/production_choice_card.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'production_banner_fixture.dart';
import 'production_search_fixture.dart';

Finder _key(String key) => find.byKey(ValueKey(key));
final _heading = _key('production-stability-buildings');
final _empty = _key('production-stability-empty');
final _all = _key('production-show-full-catalog');
final _search = _key('production-search');
final _cards = find.byType(ProductionChoiceCard);

void main() {
  testWidgets('only order sources from this city are offered until reset', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1080, 1700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final commands = <ProductionActionView>[];
    final options = _options();
    await tester.pumpWidget(
      searchApp(state: _scope(options), onAction: commands.add),
    );
    await tester.pumpAndSettle();
    expect(_heading, findsOneWidget);
    expect(_search, findsNothing);
    expect(_empty, findsNothing);
    expect(
      tester
          .widgetList<ProductionChoiceCard>(_cards)
          .map((card) => card.option),
      orderedEquals(options.buildings.take(5)),
    );
    expect(_all.hitTestable(), findsOneWidget);
    await tester.tap(_all);
    await tester.pumpAndSettle();
    expect(_heading, findsNothing);
    expect(_search, findsOneWidget);
    expect(find.text('Granary'), findsOneWidget);
    await tester.enterText(_search, 'warr');
    await tester.pumpAndSettle();
    expect(find.text('Warrior'), findsOneWidget);
    expect(commands, isEmpty);
  });

  testWidgets('opening and inspecting never replaces an active order', (
    tester,
  ) async {
    const size = Size(900, 1080);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final actions = <ProductionActionView>[];
    await tester.pumpWidget(
      bannerApp(
        options: _options(busy: true),
        modal: true,
        stabilityOnly: true,
        onAction: actions.add,
        size: size,
      ),
    );
    await tester.pumpAndSettle();
    expect(_key('production-active-banner'), findsOneWidget);
    expect(_cards, findsOneWidget);
    expect(
      find.widgetWithText(ProductionChoiceCard, 'Monument'),
      findsOneWidget,
    );
    expect(_key('production-buildable-only'), findsNothing);
    expect(actions, isEmpty);
    await tester.tap(find.byTooltip('Details: Monument'));
    await tester.pumpAndSettle();
    await tester.tap(_key('close-production-details'));
    await tester.pumpAndSettle();
    expect(_heading, findsOneWidget);
    expect(actions, isEmpty);
    await tester.tap(find.text('Monument'));
    await tester.pumpAndSettle();
    expect(_key('production-change-dialog'), findsOneWidget);
    expect(actions, isEmpty);
    await tester.tap(_key('production-change-cancel'));
    await tester.pumpAndSettle();
    expect(_heading, findsOneWidget);
    expect(actions, isEmpty);
    await tester.tap(find.text('Monument'));
    await tester.pumpAndSettle();
    await tester.tap(_key('production-change-confirm'));
    await tester.pumpAndSettle();
    final command = actions.single as StartBuildingActionView;
    expect(command.cityId, 'preview-city');
    expect(command.building, 'monument');
  });

  testWidgets('refresh uses fresh options and respects a local reset', (
    tester,
  ) async {
    const loading = ProductionState.loading(
      'preview-city',
      catalogOpen: true,
      stabilityOnly: true,
    );
    final available = _scope(_options());
    await tester.pumpWidget(searchApp(state: available));
    expect(_cards, findsWidgets);
    await tester.pumpWidget(searchApp(state: loading));
    await tester.pumpWidget(searchApp(state: _scope(searchOptions())));
    await tester.pumpAndSettle();
    expect(_cards, findsNothing);
    expect(_empty, findsOneWidget);
    await tester.tap(_all);
    await tester.pumpAndSettle();
    await tester.pumpWidget(searchApp(state: loading));
    await tester.pumpWidget(searchApp(state: available));
    await tester.pumpAndSettle();
    expect(_search, findsOneWidget);
    expect(_heading, findsNothing);
    await tester.pumpWidget(
      searchApp(state: _scope(_options(cityId: 'other'))),
    );
    await tester.pumpAndSettle();
    expect(_heading, findsOneWidget);
    expect(_search, findsNothing);
  });

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets(
      'empty stability catalog can be left at 320px 200% in $locale',
      (tester) async {
        const size = Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          bannerApp(
            options: searchOptions(),
            modal: true,
            stabilityOnly: true,
            locale: locale.languageCode,
            size: size,
            scale: 2,
          ),
        );
        await tester.pumpAndSettle();
        final l10n = lookupAonwLocalizations(locale);
        expect(find.text(l10n.productionStabilityEmpty), findsOneWidget);
        expect(_cards, findsNothing);
        await tester.ensureVisible(_all);
        await tester.pumpAndSettle();
        expect(_all.hitTestable(), findsOneWidget);
        expect(tester.getSize(_all).height, greaterThanOrEqualTo(48));
        await tester.tap(_all);
        await tester.pumpAndSettle();
        expect(_empty, findsNothing);
        expect(_search, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

ProductionState _scope(ProductionOptionsView options) => ProductionState(
  cityId: options.cityId,
  options: options,
  catalogOpen: true,
  stabilityOnly: true,
);

ProductionOptionsView _options({
  String cityId = 'preview-city',
  bool busy = false,
}) {
  final base = searchOptions(cityId: cityId);
  final active = bannerOptions();
  ProductionOptionView choice(String id, {ProductionOptionView? whenBusy}) {
    final option = busy && whenBusy != null ? whenBusy : base.buildings.first;
    return ProductionOptionView(
      target: BuildingProductionTargetView(id),
      cost: option.cost,
      blocker: option.blocker,
      forecast: option.forecast,
      availability: option.availability,
    );
  }

  return ProductionOptionsView(
    stamp: base.stamp,
    cityId: cityId,
    currentTarget: busy ? const BuildingProductionTargetView('townHall') : null,
    investedProduction: busy ? active.investedProduction : 0,
    productionOverflow: 0,
    rushQuote: busy ? active.rushQuote : base.rushQuote,
    buildings: [
      choice('townHall', whenBusy: active.currentOption),
      choice('courthouse', whenBusy: base.buildings[1]), // blocked
      choice('governorsOffice', whenBusy: base.buildings[2]), // locked tech
      choice('ministries', whenBusy: base.buildings[4]), // completed
      choice('monument'),
      base.buildings.first,
    ],
    units: base.units,
    projects: base.projects,
    wonders: base.wonders,
    specializations: base.specializations,
  );
}
