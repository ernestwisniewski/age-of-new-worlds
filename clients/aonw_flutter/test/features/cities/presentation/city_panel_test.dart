import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  testWidgets('disables every founding action when the panel is read only', (
    tester,
  ) async {
    var actions = 0;
    final options = testCityFoundingOptionsView(
      selectedControlledHexes: const [(col: 1, row: 0)],
      canConfirm: true,
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: CityPanel(
            enabled: false,
            state: CityState(
              founderUnitId: options.founderUnitId,
              foundingOptions: options,
            ),
            city: null,
            onToggleFoundingHex: (_) => actions++,
            onConfirmFounding: () => actions++,
            onCancelFounding: () => actions++,
            onStartManagement: (_) => actions++,
            onCancelManagement: () => actions++,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('toggle-founding-tiles')));
    await tester.pump();
    final list = find.byType(CheckboxListTile);
    expect(list, findsNWidgets(2));
    for (final tile in tester.widgetList<CheckboxListTile>(list)) {
      expect(tile.onChanged, isNull);
    }
    for (final key in ['confirm-city-founding', 'cancel-city-founding']) {
      final button = find.byKey(ValueKey(key));
      expect(tester.widget<AonwToolbarButton>(button).onPressed, isNull);
      await tester.tap(button);
    }
    expect(actions, 0);
    expect(find.text('Initial territory'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
  });

  testWidgets('shows city yield, territory and automatically worked hexes', (
    tester,
  ) async {
    CityManagementMode? managementMode;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
            child: CityPanel(
              state: CityState(
                cityId: 'preview-city',
                inspection: testCityInspectionView(),
              ),
              city: testCityView(),
              onToggleFoundingHex: (_) {},
              onConfirmFounding: () {},
              onCancelFounding: () {},
              onStartManagement: (value) => managementMode = value,
              onCancelManagement: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Preview City'), findsOneWidget);
    expect(find.textContaining('Food 1'), findsOneWidget);
    expect(find.textContaining('/4'), findsOneWidget);
    expect(find.text('Worked hexes: 1/1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('start-worked-hex-management')));
    expect(managementMode, CityManagementMode.workedHexes);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps founding choices accessible and exact', (tester) async {
    var confirms = 0;
    var cancels = 0;
    final options = testCityFoundingOptionsView(
      selectedControlledHexes: const [(col: 1, row: 0)],
      canConfirm: true,
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: CityPanel(
            state: CityState(
              founderUnitId: options.founderUnitId,
              foundingOptions: options,
            ),
            city: null,
            onToggleFoundingHex: (_) {},
            onConfirmFounding: () => confirms += 1,
            onCancelFounding: () => cancels += 1,
            onStartManagement: (_) {},
            onCancelManagement: () {},
          ),
        ),
      ),
    );

    expect(find.text('Initial territory'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-city-founding')));
    expect(confirms, 1);
    await tester.tap(find.byKey(const ValueKey('cancel-city-founding')));
    expect(cancels, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders feature copy through the Polish ARB catalog', (
    tester,
  ) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('pl'),
        home: Scaffold(
          body: CityPanel(
            state: CityState(
              cityId: 'preview-city',
              inspection: testCityInspectionView(),
            ),
            city: testCityView(),
            onToggleFoundingHex: (_) {},
            onConfirmFounding: () {},
            onCancelFounding: () {},
            onStartManagement: (_) {},
            onCancelManagement: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Właściciel:'), findsOneWidget);
    expect(find.textContaining('Żywność 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
