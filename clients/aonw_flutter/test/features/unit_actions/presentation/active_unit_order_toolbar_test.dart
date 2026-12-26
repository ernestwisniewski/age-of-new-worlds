import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_action_strip.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/visible_unit_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/action_deck_state.dart';
import 'package:aonw_flutter/features/unit_actions/presentation/active_unit_order_toolbar.dart';
import 'package:aonw_flutter/features/unit_actions/presentation/unit_action_deck.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/active_unit_orders.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/archived_golden.dart';
import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

part 'active_unit_order_caption_cases.dart';
part 'active_unit_order_layout_cases.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  _layoutCases();
  _localizedCaptionCases();
  for (final sample in [
    (ActiveUnitOrderKindView.founding, 'Cancel'),
    (ActiveUnitOrderKindView.autoExplore, 'Cancel exploration'),
    (ActiveUnitOrderKindView.autoWork, 'Cancel auto work'),
    (ActiveUnitOrderKindView.workerJob, 'Cancel improvement build'),
    (ActiveUnitOrderKindView.workerAssignment, 'End work'),
    (ActiveUnitOrderKindView.excavation, 'Cancel artifact excavation'),
    (ActiveUnitOrderKindView.healing, 'Stop healing'),
    (ActiveUnitOrderKindView.fortification, 'Stop fortifying'),
    (ActiveUnitOrderKindView.other, 'Cancel'),
  ]) {
    testWidgets('the HUD shows the ${sample.$1.name} cancellation control', (
      tester,
    ) async {
      var cancellations = 0;
      await _pump(
        tester,
        options: _options(order: _order(sample.$1)),
        onCancel: () => cancellations++,
        onRoutine: (_) =>
            fail('Active orders use their captured cancellation.'),
      );
      final finder = find.byKey(const ValueKey(('unit-action', 'cancel')));
      final button = tester.widget<AonwToolbarButton>(finder);
      expect(button.tooltip, sample.$2);
      expect(button.label, sample.$2);
      expect(button.showLabel, isTrue);
      expect(button.selected, isTrue);
      expect(button.danger, isTrue);
      expect(find.byKey(const ValueKey(('unit-action', 'skip'))), findsNothing);
      expect(
        find.byKey(const ValueKey(('unit-action', 'fortify'))),
        findsNothing,
      );
      await tester.tap(finder);
      expect(cancellations, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('typed cancellation keeps its own native availability', (
    tester,
  ) async {
    var cancellations = 0;
    await _pump(
      tester,
      options: _options(
        order: _order(ActiveUnitOrderKindView.workerJob),
        genericCancelAvailable: false,
      ),
      onCancel: () => cancellations++,
    );
    final finder = find.byKey(const ValueKey(('unit-action', 'cancel')));
    expect(tester.widget<AonwToolbarButton>(finder).onPressed, isNotNull);
    await tester.tap(finder);
    expect(cancellations, 1);
  });

  testWidgets('typed blocker explains the disabled order cancellation', (
    tester,
  ) async {
    await _pump(
      tester,
      options: _options(
        order: _order(
          ActiveUnitOrderKindView.workerAssignment,
          rejection: ActiveUnitOrderCancellationRejectionCodeView.matchFinished,
        ),
      ),
      onCancel: () => fail('Native blocker must disable cancellation.'),
    );
    final button = tester.widget<AonwToolbarButton>(
      find.byKey(const ValueKey(('unit-action', 'cancel'))),
    );
    expect(button.onPressed, isNull);
    expect(button.tooltip, 'End work · The match has already finished.');
    expect(button.label, 'End work');
  });

  testWidgets('healing starts the existing fortification command', (
    tester,
  ) async {
    final actions = <UnitActionKindView>[];
    await _pump(tester, options: _options(), onRoutine: actions.add);
    final finder = find.byKey(const ValueKey(('unit-action', 'fortify')));
    final button = tester.widget<AonwToolbarButton>(finder);
    expect(button.tooltip, 'Heal');
    expect(button.icon, AonwToolbarIconData.heartPlus);
    await tester.tap(finder);
    expect(actions, [UnitActionKindView.fortify]);
  });

  for (final mode in [
    'read-only',
    'pending',
    'refreshing',
    'no-captured-entry',
  ]) {
    testWidgets('active order disables input during $mode', (tester) async {
      await _pump(
        tester,
        options: _options(order: _order(ActiveUnitOrderKindView.healing)),
        enabled: mode != 'read-only',
        pending: mode == 'pending',
        loading: mode == 'refreshing',
        onCancel: mode == 'no-captured-entry'
            ? null
            : () => fail('The current input gate must disable cancellation.'),
      );
      final finder = find.byKey(const ValueKey(('unit-action', 'cancel')));
      expect(tester.widget<AonwToolbarButton>(finder).onPressed, isNull);
    });
  }
}

ActiveUnitOrderView _order(
  ActiveUnitOrderKindView kind, {
  ActiveUnitOrderCancellationRejectionCodeView? rejection,
}) => ActiveUnitOrderView(
  kind: kind,
  cancelCommand: switch (kind) {
    ActiveUnitOrderKindView.workerJob =>
      ActiveUnitOrderCancelCommandView.workerJobCancel,
    ActiveUnitOrderKindView.workerAssignment =>
      ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
    _ => ActiveUnitOrderCancelCommandView.unitCancel,
  },
  cancellationRejectionCode: rejection,
);

UnitActionOptionsView _options({
  ActiveUnitOrderView? order,
  bool genericCancelAvailable = true,
  List<ActiveUnitOrderView>? orders,
  QueuedUnitMoveView? move,
  bool skipped = false,
}) => UnitActionOptionsView(
  stamp: testSessionStamp(),
  unitId: 'native-unit',
  canFortify: true,
  canSkip: true,
  canCancel: genericCancelAvailable,
  canHeal: order?.kind != ActiveUnitOrderKindView.fortification,
  activeOrders: orders ?? [?order],
  queuedMove: move,
  isTurnSkipped: skipped,
  hasCancelableOrder:
      order != null || orders?.isNotEmpty == true || skipped || move != null,
  cancelRejectionCode: genericCancelAvailable
      ? null
      : UnitRoutineActionRejectionCodeView.unitDefinitionMissing,
  movementUnitsPerPoint: 2,
);

Future<void> _pump(
  WidgetTester tester, {
  required UnitActionOptionsView options,
  VoidCallback? onCancel,
  ValueChanged<UnitActionKindView>? onRoutine,
  Locale locale = const Locale('en'),
  bool enabled = true,
  bool pending = false,
  bool loading = false,
}) async {
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      home: Scaffold(
        body: Builder(
          builder: (context) => MapSelectionActionStrip(
            identity: options.unitId,
            groups: UnitActionDeck.toolbarGroups(
              context,
              state: ActionDeckViewState(
                unitId: options.unitId,
                options: options,
                loading: loading,
                inFlightAction: pending ? UnitActionKindView.cancel : null,
              ),
              logistics: null,
              enabled: enabled,
              onAction: onRoutine ?? (_) {},
              onCancelActiveOrder: onCancel,
              onLogisticsAction: (_) {},
              cityNames: const {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
