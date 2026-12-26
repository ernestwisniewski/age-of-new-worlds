import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

const _first = (col: 2, row: 3);
const _second = (col: 2, row: 4);
const _unknown = (col: 3, row: 2);
final _toggle = find.byKey(const ValueKey('toggle-founding-tiles'));
final _secondChoice = find.byKey(const ValueKey(('founding-tile', _second)));

void main() {
  testWidgets('a drag in the order card reaches the last founding tile', (
    tester,
  ) async {
    final toggles = <MapHexCoordinate>[];
    await tester.pumpWidget(
      _app(onToggle: toggles.add, embedded: true, scale: 2),
    );
    await tester.ensureVisible(_toggle);
    await tester.pumpAndSettle();
    await tester.tap(_toggle);
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('order-card-scroll'));
    expect(_secondChoice.hitTestable(), findsNothing);
    for (var i = 0; i < 6; i++) {
      await tester.drag(card, const Offset(0, -180));
      await tester.pumpAndSettle();
    }
    expect(_secondChoice.hitTestable(), findsOneWidget);
    await tester.tap(_secondChoice);
    expect(toggles, [_second]);
  });

  testWidgets(
    'a tile can be identified and toggled without exposing its address',
    (tester) async {
      final toggles = <MapHexCoordinate>[];
      await tester.pumpWidget(_app(onToggle: toggles.add));
      expect(
        find.text('Choose the highlighted tiles on the map.'),
        findsOneWidget,
      );
      expect(find.text('0 of 2'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.text('Forest · South (1)'), findsOneWidget);
      expect(find.text('Forest · South (2)'), findsOneWidget);
      expect(find.text('Southeast'), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d+,\s*\d+')), findsNothing);
      expect(find.bySemanticsLabel('Forest · South (2)'), findsOneWidget);
      expect(tester.widget<CheckboxListTile>(_secondChoice).value, isFalse);
      await tester.tap(_secondChoice);
      expect(toggles, [_second]);

      await tester.pumpWidget(_app(onToggle: toggles.add, loading: true));
      expect(tester.widget<CheckboxListTile>(_secondChoice).onChanged, isNull);
      await tester.pumpWidget(_app(onToggle: toggles.add, selected: [_second]));
      expect(find.text('1 of 2'), findsOneWidget);
      expect(tester.widget<CheckboxListTile>(_secondChoice).value, isTrue);
      expect(find.text('Forest · South (2)'), findsOneWidget);
      await tester.tap(_secondChoice);
      expect(toggles, [_second, _second]);
      await tester.tap(_toggle);
      await tester.pump();
      expect(_secondChoice, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('$locale wraps the alternative tile list at 200%', (
      tester,
    ) async {
      await tester.pumpWidget(_app(locale: locale, scale: 2, onToggle: (_) {}));
      await tester.ensureVisible(_toggle);
      await tester.tap(_toggle);
      await tester.pump();
      await tester.ensureVisible(_secondChoice);
      await tester.pump();
      expect(_secondChoice.hitTestable(), findsOneWidget);
      final l10n = lookupAonwLocalizations(locale);
      expect(
        find.text(
          '${l10n.hexInspectionTerrain('forest')} · '
          '${l10n.locationDirection('south')} (2)',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _app({
  required ValueChanged<MapHexCoordinate> onToggle,
  List<MapHexCoordinate> selected = const [],
  bool loading = false,
  bool embedded = false,
  Locale locale = const Locale('en'),
  double scale = 1,
}) {
  final available = [
    _second,
    _unknown,
    _first,
    if (embedded) ...[(col: 1, row: 1), (col: 2, row: 1), (col: 3, row: 1)],
  ]..removeWhere(selected.contains);
  final options = CityFoundingOptionsView(
    stamp: testSessionStamp(),
    founderUnitId: 'settler',
    center: const (col: 2, row: 2),
    selectedControlledHexes: selected,
    availableControlledHexes: available,
    rankedAvailableControlledHexes: available,
    requiredControlledHexes: 2,
    maximumRadius: 2,
    canConfirm: false,
  );
  final panel = CityPanel(
    state: CityState(
      founderUnitId: options.founderUnitId,
      foundingOptions: options,
      loading: loading,
    ),
    city: null,
    showFoundingActions: !embedded,
    foundingTerrainAt: (tile) => tile == _unknown ? null : MapTerrain.forest,
    onToggleFoundingHex: onToggle,
    onConfirmFounding: () => fail('A preview is not a command'),
    onCancelFounding: () {},
    onStartManagement: (_) {},
    onCancelManagement: () {},
  );
  return LocalizedTestApp(
    locale: locale,
    theme: AonwTheme.dark,
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(
          width: 280,
          height: embedded ? 240 : null,
          child: embedded
              ? SingleChildScrollView(
                  key: const ValueKey('order-card-scroll'),
                  child: panel,
                )
              : panel,
        ),
      ),
    ),
  );
}
