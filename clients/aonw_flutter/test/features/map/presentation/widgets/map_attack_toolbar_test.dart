import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_attack_toolbar_fixture.dart';

void main() {
  for (final size in [
    const Size(390, 844),
    const Size(667, 375),
    const Size(1440, 900),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('attack choice and cancellation fit $size PL $scale', (
        tester,
      ) async {
        final fixture = AttackToolbarFixture();
        await fixture.pump(tester, size: size, scale: scale);
        final button = tester.widget<AonwToolbarButton>(
          find.byKey(const ValueKey('unit-attack-targeting')),
        );
        expect(button.badgeLabel, '1');
        expect(button.prominent, isTrue);
        expect(button.onPressed, isNotNull);
        await fixture.start(tester);
        expect(fixture.ready.interaction.attackTargeting, isNotNull);
        expect(fixture.ready.interaction.moveTargeting, isFalse);
        expect(find.byKey(const ValueKey('unit-move-targeting')), findsNothing);
        expect(
          find.byKey(const ValueKey(('unit-action', 'skip'))),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('attack-targeting-instruction')),
          findsOneWidget,
        );
        final cancel = find.byKey(const ValueKey('cancel-attack-targeting'));
        expect(cancel.hitTestable(), findsOneWidget);
        expect(tester.widget<AonwToolbarButton>(cancel).showLabel, isTrue);
        if (scale > 1) {
          final label = find.descendant(
            of: cancel,
            matching: find.text('Przerwij atak'),
          );
          expect(
            tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
            isFalse,
          );
          expect(
            tester.getSize(cancel).width,
            lessThanOrEqualTo(
              tester
                  .getSize(find.byKey(const ValueKey('map-bottom-dock')))
                  .width,
            ),
          );
        } else {
          expect(tester.getSize(cancel).width, 136);
        }
        await tester.tap(cancel);
        await tester.pumpAndSettle();
        expect(fixture.ready.interaction.attackTargeting, isNull);
        expect(fixture.ready.interaction.selectedUnitId, 'preview-commander');
        expect(fixture.ready.interaction.selected, (col: 0, row: 0));
        expect(fixture.session.combatPreviewCalls, 0);
        expect(fixture.session.combatAttackCalls, 0);
        expect(
          find.byKey(const ValueKey('unit-attack-targeting')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('zero legal targets still permits mode without a badge or glow', (
    tester,
  ) async {
    final fixture = AttackToolbarFixture(empty: true);
    await fixture.pump(tester);
    final button = tester.widget<AonwToolbarButton>(
      find.byKey(const ValueKey('unit-attack-targeting')),
    );
    expect(button.badgeLabel, isNull);
    expect(button.prominent, isFalse);
    await fixture.start(tester);
    expect(fixture.ready.interaction.attackTargeting, isNotNull);
    fixture.controller.select((col: 1, row: 0));
    await tester.pumpAndSettle();
    expect(fixture.session.combatPreviewCalls, 0);
    expect(fixture.session.combatAttackCalls, 0);
    expect(fixture.ready.interaction.selectedUnitId, 'preview-commander');
  });

  testWidgets('engine blocker dims Attack and explains why it is unavailable', (
    tester,
  ) async {
    final fixture = AttackToolbarFixture(
      rejection: CombatRejectionCodeView.attackerExhausted,
    );
    await fixture.pump(tester);
    final finder = find.byKey(const ValueKey('unit-attack-targeting'));
    final button = tester.widget<AonwToolbarButton>(finder);
    expect(button.onPressed, isNull);
    expect(button.tooltip, contains('wyczerpana'));
    expect(button.disabledOpacity, 0.68);
    await tester.tap(finder);
    expect(fixture.ready.interaction.attackTargeting, isNull);
    expect(fixture.session.combatPreviewCalls, 0);
  });

  testWidgets('native capability hides Attack even with an exhausted blocker', (
    tester,
  ) async {
    final fixture = AttackToolbarFixture(
      supportsAttack: false,
      unitKind: VisibleUnitKind.worker,
      rejection: CombatRejectionCodeView.attackerExhausted,
    );
    await fixture.pump(tester);
    expect(find.byKey(const ValueKey('unit-attack-targeting')), findsNothing);
    expect(fixture.controller.canStartAttackTargeting, isFalse);
    expect(fixture.session.combatPreviewCalls, 0);
  });

  testWidgets(
    'existing engine order retains inspection and cancel instead of Attack',
    (tester) async {
      final fixture = AttackToolbarFixture(
        hasCancelableOrder: true,
        activeOrder: const ActiveUnitOrderView(
          kind: ActiveUnitOrderKindView.fortification,
          cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
          cancellationRejectionCode: null,
        ),
      );
      await fixture.pump(tester);
      expect(find.byKey(const ValueKey('unit-attack-targeting')), findsNothing);
      expect(find.byKey(const ValueKey('inspect-selection')), findsOneWidget);
      expect(
        find.byKey(const ValueKey(('unit-action', 'cancel'))),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'legal map click opens forecast and modal Cancel sends no command',
    (tester) async {
      final fixture = AttackToolbarFixture();
      await fixture.pump(tester, scale: 2);
      await fixture.preview(tester);
      expect(
        find.byKey(const ValueKey('combat-preview-modal')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('combat-forecast-card')),
        findsOneWidget,
      );
      final location = find.byKey(const ValueKey('combat-defender-location'));
      final l10n = tester.element(location).aonwL10n;
      expect(
        tester.widget<Text>(location).data,
        '${l10n.hexLabel(1, 0)} · ${l10n.hexInspectionTerrain('coast')}',
      );
      expect(fixture.session.combatPreviewCalls, 1);
      final modeCancel = find.byKey(const ValueKey('cancel-attack-targeting'));
      expect(modeCancel, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('map-selection-context')),
          matching: modeCancel,
        ),
        findsNothing,
      );
      final cancel = find.byKey(const ValueKey('cancel-combat-preview'));
      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('combat-preview-modal')), findsNothing);
      expect(fixture.ready.interaction.attackTargeting, isNull);
      expect(fixture.session.combatAttackCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'modal confirm callback issues one command even when activated twice',
    (tester) async {
      final fixture = AttackToolbarFixture();
      await fixture.pump(tester);
      await fixture.preview(tester);
      final button = tester.widget<TextButton>(
        find.byKey(const ValueKey('confirm-combat-preview')),
      );
      button.onPressed!();
      button.onPressed!();
      await tester.pumpAndSettle();
      expect(fixture.session.combatAttackCalls, 1);
      expect(fixture.session.lastCombatAttack!.preview.target.id, 'defender');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'rejected confirmation stays cancelable and needs a fresh preview',
    (tester) async {
      final fixture = AttackToolbarFixture();
      await fixture.pump(tester);
      await fixture.preview(tester);
      final oldConfirm = tester
          .widget<TextButton>(
            find.byKey(const ValueKey('confirm-combat-preview')),
          )
          .onPressed!;
      oldConfirm();
      await tester.pumpAndSettle();
      expect(fixture.session.combatAttackCalls, 1);
      expect(fixture.controller.canConfirmCombat, isFalse);
      expect(fixture.ready.interaction.combat?.failure, isNotNull);
      expect(
        find.byKey(const ValueKey('combat-preview-modal')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextButton>(
              find.byKey(const ValueKey('confirm-combat-preview')),
            )
            .onPressed,
        isNull,
      );
      oldConfirm();
      expect(fixture.session.combatAttackCalls, 1);
      await tester.tap(find.byKey(const ValueKey('cancel-combat-preview')));
      await tester.pumpAndSettle();
      expect(fixture.ready.interaction.attackTargeting, isNull);
      expect(fixture.ready.interaction.combat, isNull);
      await fixture.preview(tester);
      expect(fixture.session.combatPreviewCalls, 2);
      expect(fixture.controller.canConfirmCombat, isTrue);
      expect(
        tester
            .widget<TextButton>(
              find.byKey(const ValueKey('confirm-combat-preview')),
            )
            .onPressed,
        isNotNull,
      );
      expect(fixture.session.combatAttackCalls, 1);
      oldConfirm();
      expect(fixture.session.combatAttackCalls, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
