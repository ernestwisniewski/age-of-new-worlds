import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_action_strip.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_selection_toolbar_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });

  for (final sample in [
    (
      name: 'injured_phone',
      size: const Size(390, 844),
      order: null,
      queued: null,
      healing: true,
      skipped: false,
      inset: 24.0,
    ),
    (
      name: 'healing_phone',
      size: const Size(390, 844),
      order: _order(ActiveUnitOrderKindView.healing),
      queued: null,
      healing: true,
      skipped: false,
      inset: 24.0,
    ),
    (
      name: 'fortified_landscape',
      size: const Size(667, 375),
      order: _order(ActiveUnitOrderKindView.fortification),
      queued: null,
      healing: false,
      skipped: false,
      inset: 21.0,
    ),
    (
      name: 'worker_job_desktop',
      size: const Size(1440, 900),
      order: _order(ActiveUnitOrderKindView.workerJob),
      queued: null,
      healing: true,
      skipped: false,
      inset: 0.0,
    ),
    (
      name: 'worker_assignment_phone',
      size: const Size(390, 844),
      order: _order(ActiveUnitOrderKindView.workerAssignment),
      queued: null,
      healing: true,
      skipped: false,
      inset: 24.0,
    ),
    (
      name: 'queued_and_skipped_phone',
      size: const Size(390, 844),
      order: null,
      queued: const QueuedUnitMoveView(futureTurns: 3),
      healing: true,
      skipped: true,
      inset: 24.0,
    ),
    (
      name: 'queued_unknown_eta_landscape',
      size: const Size(667, 375),
      order: null,
      queued: const QueuedUnitMoveView(futureTurns: null),
      healing: false,
      skipped: false,
      inset: 21.0,
    ),
    (
      name: 'blocked_worker_job_desktop',
      size: const Size(1440, 900),
      order: _order(
        ActiveUnitOrderKindView.workerJob,
        rejection:
            ActiveUnitOrderCancellationRejectionCodeView.turnPlayerNotActive,
      ),
      queued: null,
      healing: true,
      skipped: false,
      inset: 0.0,
    ),
    (
      name: 'excavation_landscape',
      size: const Size(667, 375),
      order: _order(ActiveUnitOrderKindView.excavation),
      queued: null,
      healing: true,
      skipped: false,
      inset: 24.0,
    ),
    (
      name: 'other_phone',
      size: const Size(390, 844),
      order: _order(ActiveUnitOrderKindView.other),
      queued: null,
      healing: true,
      skipped: false,
      inset: 24.0,
    ),
  ]) {
    testWidgets('active order dock ${sample.name} pl200', (tester) async {
      tester.view.padding = FakeViewPadding(bottom: sample.inset);
      addTearDown(tester.view.resetPadding);
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        activeOrder: sample.order,
        queuedMove: sample.queued,
        canHeal: sample.healing,
        isTurnSkipped: sample.skipped,
        movementTargetingAvailable: switch (sample.order?.kind) {
          ActiveUnitOrderKindView.workerJob ||
          ActiveUnitOrderKindView.workerAssignment ||
          ActiveUnitOrderKindView.excavation => false,
          _ => null,
        },
      );
      await fixture.pump(
        tester,
        size: sample.size,
        locale: const Locale('pl'),
        textScale: 2,
      );
      final command = find.byKey(const ValueKey('end-turn'));
      expect(command.hitTestable(), findsOneWidget);
      final dock = tester.getRect(
        find.byKey(const ValueKey('map-bottom-dock')),
      );
      expect(dock.bottom, lessThanOrEqualTo(sample.size.height - sample.inset));
      final row = tester.getRect(find.byType(MapSelectionActionStrip));
      expect(row.height, 48);
      expect(row.top, greaterThanOrEqualTo(0));
      expect(row.bottom, lessThanOrEqualTo(sample.size.height - sample.inset));
      expect(row.bottom, lessThanOrEqualTo(tester.getRect(command).top));

      if (sample.order case final order?) {
        final cancel = find.byKey(const ValueKey(('unit-action', 'cancel')));
        await tester.ensureVisible(cancel);
        final button = tester.widget<AonwToolbarButton>(cancel);
        expect(button.icon, switch (order.kind) {
          ActiveUnitOrderKindView.healing => AonwToolbarIconData.heartPlus,
          ActiveUnitOrderKindView.fortification => AonwToolbarIconData.defense,
          _ => AonwToolbarIconData.close,
        });
        expect(button.selected, isTrue);
        expect(button.danger, isTrue);
        expect(button.showLabel, isTrue);
        expect(button.onPressed != null, order.canCancel);
        expect(tester.getSize(cancel).height, 48);
        expect(tester.getSize(cancel).width, greaterThanOrEqualTo(48));
        expect(find.byKey(const ValueKey('unit-move-targeting')), findsNothing);
        expect(find.byKey(const ValueKey('cancel-map-decision')), findsNothing);
      } else if (sample.queued case final queued?) {
        final move = tester.widget<AonwToolbarButton>(
          find.byKey(const ValueKey('unit-move-targeting')),
        );
        expect(move.selected, isTrue);
        expect(move.danger, isTrue);
        expect(move.badgeLabel, queued.futureTurns?.toString());
        expect(move.onPressed, isNotNull);
        final skip = tester.widget<AonwToolbarButton>(
          find.byKey(const ValueKey(('unit-action', 'skip'))),
        );
        expect(skip.selected, sample.skipped);
        expect(skip.danger, sample.skipped);
      } else {
        final heal = tester.widget<AonwToolbarButton>(
          find.byKey(const ValueKey(('unit-action', 'fortify'))),
        );
        expect(heal.icon, AonwToolbarIconData.heartPlus);
        expect(heal.tooltip, 'Lecz');
      }
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('selection-toolbar-golden')),
        matchesGoldenFile('goldens/active_order_${sample.name}_pl_200.png'),
      );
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
