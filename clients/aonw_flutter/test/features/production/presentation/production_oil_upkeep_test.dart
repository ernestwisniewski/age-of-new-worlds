import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/presentation/production_change_dialog.dart';
import 'package:aonw_flutter/features/production/presentation/production_unit_choice.dart';
import 'package:aonw_flutter/features/production/presentation/production_unit_details.dart';
import 'package:aonw_flutter/features/production/read_model/production_details_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'production_details_effects_fixture.dart';
import 'production_details_fixture.dart';

const _target = UnitProductionTargetView(VisibleUnitKind.tank);
const _stock = [
  {MapResource.oil: 4},
];
const _phone = Size(320, 568);

void main() {
  final options = detailsOptions(_target, oilUpkeep: 2, resources: _stock);

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('separate fuel costs fit a phone at 200% in $locale', (
      tester,
    ) async {
      final text = await AonwLocalizations.delegate.load(locale);
      final cost =
          '${text.productionOneTimeCost} · ${text.presentationName('oil')} 4';
      final upkeep = text.productionOilUpkeep(2);
      final actions = <ProductionActionView>[];
      await _show(tester, _choice(options, actions), locale: locale);
      expect(find.text('$cost\n$upkeep'), findsOneWidget);
      final button = find.widgetWithText(
        FilledButton,
        text.productionText('produce'),
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      final action = actions.single as StartUnitProductionActionView;
      expect(action.resourceOptionIndex, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('stock choice and projected upkeep are independent', (
    tester,
  ) async {
    final variants = detailsOptions(
      _target,
      oilUpkeep: 3,
      resources: const [
        {MapResource.oil: 5},
        {MapResource.iron: 2},
      ],
    );
    await _show(tester, _choice(variants, []));
    expect(find.text('One-time cost'), findsOneWidget);
    expect(find.text('Upkeep · 3 oil/turn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no upkeep is inferred from unit type or production cost', (
    tester,
  ) async {
    await _show(
      tester,
      _choice(detailsOptions(_target, resources: _stock), []),
    );
    expect(find.text('Oil 4'), findsOneWidget);
    expect(find.textContaining('One-time cost'), findsNothing);
    expect(find.textContaining('oil/turn'), findsNothing);
  });

  testWidgets('logistics and stock costs remain distinct in details', (
    tester,
  ) async {
    final details = detailFixture(options, _target);
    await _show(
      tester,
      ProductionUnitDetails(
        option: details.option,
        effects: details.effects as UnitProductionDetailsView,
      ),
    );
    final upkeep = find.text('Upkeep · 2 oil/turn');
    final once = find.text('ONE-TIME COST');
    expect(
      tester.getBottomLeft(upkeep).dy,
      lessThan(tester.getTopLeft(once).dy),
    );
    expect(find.text('Oil 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the queue confirmation keeps upkeep separate from free stock', (
    tester,
  ) async {
    var confirmed = false;
    await _show(
      tester,
      ProductionChangeDialog(
        cityName: 'Rome',
        options: options,
        target: _target,
        released: '',
        allocated: 'Oil 4',
        freeAfter: 'Oil 7',
        onConfirm: () => confirmed = true,
        onCancel: () {},
      ),
    );
    expect(find.text('One-time cost · Oil 4'), findsOneWidget);
    expect(find.textContaining('Oil 7'), findsOneWidget);
    expect(find.text('Upkeep · 2 oil/turn'), findsOneWidget);
    expect(confirmed, isFalse);
    final button = find.byKey(const ValueKey('production-change-confirm'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    expect(confirmed, isTrue);
    expect(tester.takeException(), isNull);
  });
}

Widget _choice(
  ProductionOptionsView options,
  List<ProductionActionView> actions,
) => ProductionUnitChoice(
  unit: options.units.single,
  cityId: options.cityId,
  active: false,
  enabled: true,
  onAction: actions.add,
  onDetails: (_) {},
);

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      theme: AonwTheme.dark,
      home: MediaQuery(
        data: const MediaQueryData(
          size: _phone,
          textScaler: TextScaler.linear(2),
        ),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
