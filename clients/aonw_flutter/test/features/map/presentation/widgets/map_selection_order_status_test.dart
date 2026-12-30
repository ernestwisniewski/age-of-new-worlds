import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_selection_toolbar_fixture.dart';

const _status = ValueKey('map-selection-order-status');
const _subtitle = ValueKey('map-selection-subtitle');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, path) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
  });

  for (final (kind, label) in [
    (ActiveUnitOrderKindView.fortification, 'Fortified'),
    (ActiveUnitOrderKindView.healing, 'Healing · +1 HP/turn'),
    (ActiveUnitOrderKindView.autoExplore, 'Auto exploration'),
    (ActiveUnitOrderKindView.autoWork, 'Automated work'),
    (ActiveUnitOrderKindView.workerJob, 'Construction'),
    (ActiveUnitOrderKindView.workerAssignment, 'Working'),
    (ActiveUnitOrderKindView.excavation, 'Excavating'),
    (ActiveUnitOrderKindView.founding, 'Founding a city'),
    (ActiveUnitOrderKindView.other, 'Order active'),
  ]) {
    testWidgets('collapsed selection shows ${kind.name}', (tester) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        activeOrder: _order(kind),
      );
      await fixture.pump(tester, hasMenu: true);
      _expectHeader(
        tester,
        label,
        hp: kind == ActiveUnitOrderKindView.healing ? '8/10' : '10/10',
      );
      expect(
        find.byKey(const ValueKey(('unit-action', 'cancel'))).hitTestable(),
        findsOneWidget,
      );
      expect(fixture.session.unitActionCalls, 0);
    });
  }

  for (final (queued, skipped, label) in [
    (null, true, 'Turn skipped'),
    (const QueuedUnitMoveView(futureTurns: null), false, 'En route'),
    (const QueuedUnitMoveView(futureTurns: 1), false, 'En route · 1 turn'),
  ]) {
    testWidgets('routine order shows $label', (tester) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        queuedMove: queued,
        isTurnSkipped: skipped,
      );
      await fixture.pump(tester, hasMenu: true);
      _expectHeader(tester, label);
    });
  }

  _supplyStatus();
  _screenSizes();
  _longLabels();
  _interactionTests();
}

void _supplyStatus() {
  for (final (supply, label) in [
    (toolbarCitySupply, 'Healing · +2 HP/turn'),
    (toolbarCutSupply, 'Healing · +1 HP/turn'),
  ]) {
    testWidgets('active healing reflects ${supply.status.name} supply', (
      tester,
    ) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        activeOrder: _order(ActiveUnitOrderKindView.healing),
        supply: supply,
      );
      await fixture.pump(tester, hasMenu: true, size: const Size(320, 568));
      _expectHeader(tester, label, hp: '8/10');
      expect(fixture.session.unitActionCalls, 0);
    });
  }
}

void _screenSizes() {
  for (final (size, scale) in [
    (const Size(320, 568), 2.0),
    (const Size(568, 320), 2.0),
    (const Size(568, 320), 1.5),
    (const Size(568, 320), 1.0),
    (const Size(667, 375), 2.0),
    (const Size(390, 844), 1.0),
  ]) {
    testWidgets('skipped and queued at $size, x$scale', (tester) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        queuedMove: const QueuedUnitMoveView(futureTurns: 3),
        isTurnSkipped: true,
        selectedHealth: (10, 10),
      );
      await fixture.pump(
        tester,
        size: size,
        hasMenu: true,
        textScale: scale,
        locale: const Locale('pl'),
      );
      _expectHeader(tester, 'Pominięto turę · W drodze · 3T');
    });
  }
}

void _longLabels() {
  for (final (language, label) in [
    ('de', 'Runde ausgesetzt · Unterwegs · 37Z'),
    ('nl', 'Beurt overgeslagen · Onderweg · 37T'),
  ]) {
    for (final size in [const Size(320, 568), const Size(568, 320)]) {
      testWidgets('$language combined status at $size, x2', (tester) async {
        final fixture = SelectionToolbarFixture(
          ToolbarSelectionSample.soldier,
          queuedMove: const QueuedUnitMoveView(futureTurns: 37),
          isTurnSkipped: true,
        );
        await fixture.pump(
          tester,
          size: size,
          hasMenu: true,
          locale: Locale(language),
        );
        _expectHeader(tester, label);
      });
    }
  }
}

void _interactionTests() {
  testWidgets('status survives details and does not replace cancel', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      activeOrder: _order(ActiveUnitOrderKindView.fortification),
      rejectedAction: UnitActionKindView.cancel,
    );
    await fixture.pump(tester, hasMenu: true);
    await tester.tap(find.byKey(_status));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('map-selection-scroll')), findsOneWidget);
    expect(find.text('Fortified'), findsOneWidget);
    expect(fixture.session.unitActionCalls, 0);
    await tester.tap(find.byKey(const ValueKey(('unit-action', 'cancel'))));
    await tester.pumpAndSettle();
    expect(fixture.session.unitActionCalls, 1);
    expect(fixture.session.lastUnitAction, UnitActionKindView.cancel);
    expect(tester.takeException(), isNull);
  });

  testWidgets('available healing is not an active order', (tester) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      canHeal: true,
    );
    await fixture.pump(tester, hasMenu: true);
    expect(find.byKey(_status), findsNothing);
  });

  testWidgets('no-menu selection retains its original summary', (tester) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      activeOrder: _order(ActiveUnitOrderKindView.fortification),
    );
    await fixture.pump(tester);
    expect(find.byKey(_status), findsNothing);
  });
}

void _expectHeader(WidgetTester tester, String label, {String hp = '10/10'}) {
  expect(find.byKey(const ValueKey('map-selection-scroll')), findsNothing);
  expect(tester.widget<Text>(find.byKey(_status)).data, label);
  final subtitle = tester.widget<Text>(find.byKey(_subtitle)).data;
  expect(subtitle, contains('0/3'));
  expect(subtitle, contains(hp));
  for (final key in [_status, _subtitle]) {
    final text = find.byKey(key);
    expect(text.hitTestable(), findsOneWidget);
    expect(
      tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
      isFalse,
      reason: key.toString(),
    );
  }
  expect(find.byKey(const ValueKey('end-turn')).hitTestable(), findsOneWidget);
  expect(tester.takeException(), isNull);
}

ActiveUnitOrderView _order(ActiveUnitOrderKindView kind) => ActiveUnitOrderView(
  kind: kind,
  cancelCommand: switch (kind) {
    ActiveUnitOrderKindView.workerJob =>
      ActiveUnitOrderCancelCommandView.workerJobCancel,
    ActiveUnitOrderKindView.workerAssignment =>
      ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
    _ => ActiveUnitOrderCancelCommandView.unitCancel,
  },
  cancellationRejectionCode: null,
);
