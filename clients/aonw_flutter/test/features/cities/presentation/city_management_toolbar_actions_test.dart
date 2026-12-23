import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_selection_panel.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  testWidgets('city toolbar offers both map modes with translated tooltips', (
    tester,
  ) async {
    final started = <CityManagementMode>[];
    await _pumpToolbar(tester, state: _state(), onStart: started.add);
    expect(find.byTooltip('Manage worked hexes'), findsOneWidget);
    expect(find.byTooltip('Choose expansion'), findsOneWidget);
    final actions = tester.widgetList<AonwToolbarButton>(
      find.byType(AonwToolbarButton),
    );
    expect(actions.map((button) => button.icon).toSet(), hasLength(2));
    expect(_key('cancel-city-management'), findsNothing);
    await tester.tap(_key('start-worked-hex-management'));
    await tester.tap(_key('start-expansion-management'));
    expect(started, [
      CityManagementMode.workedHexes,
      CityManagementMode.expansion,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('city inspection must exist before management actions appear', (
    tester,
  ) async {
    await _pumpToolbar(
      tester,
      state: const CityState.loadingCity('preview-city'),
    );
    expect(find.byType(AonwToolbarButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable expansion remains disabled beside worked hexes', (
    tester,
  ) async {
    final started = <CityManagementMode>[];
    await _pumpToolbar(
      tester,
      state: _state(expansionAvailable: false),
      onStart: started.add,
    );
    final expansion = _key('start-expansion-management');
    expect(expansion, findsOneWidget);
    expect(tester.widget<AonwToolbarButton>(expansion).onPressed, isNull);
    await tester.tap(expansion);
    expect(started, isEmpty);
    await tester.tap(_key('start-worked-hex-management'));
    expect(started, [CityManagementMode.workedHexes]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'read-only and pending city states disable start and finish actions',
    (tester) async {
      var commands = 0;
      for (final pending in [false, true]) {
        for (final mode in <CityManagementMode?>[
          null,
          ...CityManagementMode.values,
        ]) {
          final state = _state(mode: mode).copyWith(
            inFlightAction: pending
                ? const ToggleWorkedHexActionView(
                    cityId: 'preview-city',
                    target: (col: 1, row: 0),
                  )
                : null,
          );
          await _pumpToolbar(
            tester,
            state: state,
            enabled: pending,
            onStart: (_) => commands++,
            onCancel: () => commands++,
          );
          final controls = find.byType(AonwToolbarButton);
          expect(controls, mode == null ? findsNWidgets(2) : findsOneWidget);
          for (final control in controls.evaluate()) {
            expect((control.widget as AonwToolbarButton).onPressed, isNull);
            await tester.tap(find.byWidget(control.widget));
          }
        }
      }
      expect(commands, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final mode in CityManagementMode.values) {
    testWidgets(
      'external $mode actions keep the panel map hint and cancel once',
      (tester) async {
        var cancellations = 0;
        final state = _state(mode: mode);
        await tester.pumpWidget(
          _app(
            Column(
              children: [
                _panel(state),
                Builder(
                  builder: (context) => Row(
                    children: CitySelectionPanel.toolbarActions(
                      context,
                      state: state,
                      enabled: true,
                      onStartManagement: (_) =>
                          fail('Already managing the city.'),
                      onCancelManagement: () => cancellations++,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        final hint = mode == CityManagementMode.workedHexes
            ? 'Select a highlighted controlled hex on the map.'
            : 'Select a highlighted expansion hex on the map.';
        expect(find.text(hint), findsOneWidget);
        expect(find.text('Preview City'), findsOneWidget);
        expect(find.textContaining('Food 1'), findsOneWidget);
        expect(_key('open-city-economy'), findsOneWidget);
        expect(_key('start-worked-hex-management'), findsNothing);
        expect(_key('start-expansion-management'), findsNothing);
        expect(_key('cancel-city-management'), findsOneWidget);
        expect(find.byTooltip('Finish map selection'), findsOneWidget);
        final cancel = tester.widget<AonwToolbarButton>(
          _key('cancel-city-management'),
        );
        expect(cancel.icon, AonwToolbarIconData.close);
        expect(cancel.danger, isTrue);
        expect(cancel.showLabel, isTrue);
        await tester.tap(_key('cancel-city-management'));
        expect(cancellations, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'hiding idle management actions leaves city inspection accessible',
    (tester) async {
      await tester.pumpWidget(_app(_panel(_state())));
      expect(_key('start-worked-hex-management'), findsNothing);
      expect(_key('start-expansion-management'), findsNothing);
      expect(_key('open-city-economy'), findsOneWidget);
      expect(find.text('Preview City'), findsOneWidget);
      expect(find.textContaining('Food 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _key(String value) => find.byKey(ValueKey(value));

CityState _state({CityManagementMode? mode, bool expansionAvailable = true}) {
  final inspection = testCityInspectionView();
  return CityState(
    cityId: 'preview-city',
    managementMode: mode,
    inspection: expansionAvailable
        ? inspection
        : CityInspectionView(
            economy: inspection.economy,
            workedHexes: inspection.workedHexes,
            cityYield: inspection.cityYield,
            expansion: CityExpansionOptionsView(
              stamp: inspection.expansion.stamp,
              cityId: inspection.expansion.cityId,
              controlledHexes: inspection.expansion.controlledHexes,
              preferredHex: inspection.expansion.preferredHex,
              candidates: const [],
            ),
          ),
  );
}

Widget _panel(CityState state) => CityPanel(
  state: state,
  city: testCityView(),
  showManagementActions: false,
  onToggleFoundingHex: (_) {},
  onConfirmFounding: () {},
  onCancelFounding: () {},
  onStartManagement: (_) => fail('Inline management actions must be hidden.'),
  onCancelManagement: () =>
      fail('Inline management cancellation must be hidden.'),
);

Future<void> _pumpToolbar(
  WidgetTester tester, {
  required CityState state,
  bool enabled = true,
  ValueChanged<CityManagementMode>? onStart,
  VoidCallback? onCancel,
}) async {
  await tester.pumpWidget(
    _app(
      Builder(
        builder: (context) => Row(
          children: CitySelectionPanel.toolbarActions(
            context,
            state: state,
            enabled: enabled,
            onStartManagement: onStart ?? (_) {},
            onCancelManagement: onCancel ?? () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _app(Widget child) => LocalizedTestApp(
  theme: AonwTheme.dark,
  home: Scaffold(body: child),
);
