import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/combat/presentation/combat_panel.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('resolved damage and repeated XP events fit $language at 200%', (
      tester,
    ) async {
      await _pump(tester, language: language, defeated: false);
      final l10n = tester.element(find.byType(CombatPanel)).aonwL10n;
      expect(find.text('10/10'), findsOneWidget);
      expect(find.text('1/4'), findsOneWidget);
      expect(
        find.text(
          '${l10n.turnText('combatRetaliation')}: ${l10n.turnText('combatNone')}',
        ),
        findsOneWidget,
      );
      expect(
        find.text(l10n.turnText('combatEventUnitRetreated')),
        findsOneWidget,
      );
      expect(
        find.text(l10n.turnText('combatEventUnitGainedExperience')),
        findsNWidgets(2),
      );
      final last = find.byKey(const ValueKey(('combat-event', 42, 4)));
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'a defeated unit displays zero HP and the engine damage, even on overkill',
    (tester) async {
      await _pump(tester, language: 'en', defeated: true);
      expect(find.text('0/4'), findsOneWidget);
      expect(find.textContaining('-2'), findsNothing);
      expect(find.text('Outgoing damage: 5'), findsOneWidget);
      expect(find.text('Retaliation damage: None'), findsOneWidget);
      expect(find.text('Unit defeated'), findsOneWidget);
      expect(find.byKey(const ValueKey('confirm-combat')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required String language,
  required bool defeated,
}) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final preview = testCombatPreviewView();
  final execution = CombatExecutionView(
    defenderRetaliated: false,
    revision: 42,
    preview: preview,
    outcome: CombatOutcomeView(
      attackerHitPoints: 10,
      defenderHitPoints: defeated ? -2 : 1,
      attackerKilled: false,
      defenderKilled: defeated,
      defenderRetreat: defeated ? null : (col: 2, row: 0),
      outgoingDamage: defeated ? 5 : 3,
      retaliationDamage: 0,
    ),
    events: [
      CombatEventKindView.unitAttacked,
      CombatEventKindView.combatResolved,
      if (defeated)
        CombatEventKindView.unitKilled
      else ...[
        CombatEventKindView.unitRetreated,
        CombatEventKindView.unitGainedExperience,
        CombatEventKindView.unitGainedExperience,
      ],
    ],
  );
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: Locale(language),
      theme: AonwTheme.dark,
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: CombatPanel(
              state: CombatState(
                attackerUnitId: preview.attackerUnitId,
                defenderCoordinate: preview.defenderCoordinate,
                lastExecution: execution,
              ),
              onCityConquestAction: null,
              onConfirm: () =>
                  fail('A resolved combat cannot be confirmed again.'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
