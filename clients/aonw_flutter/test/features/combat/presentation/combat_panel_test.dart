import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/combat/presentation/combat_panel.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

void main() {
  testWidgets('forecast shows signed modifiers without exposing engine keys', (
    tester,
  ) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: CombatPanel(
            inDialog: true,
            showConfirmation: false,
            state: CombatState(
              attackerUnitId: 'attacker',
              defenderCoordinate: const (col: 1, row: 0),
              preview: _preview(
                attackerModifiers: const [
                  CombatModifierView(
                    kind: CombatModifierKindView.technology,
                    label: 'internal.attack',
                    target: CombatStatTargetView.attack,
                    delta: 2,
                  ),
                ],
                defenderModifiers: const [
                  CombatModifierView(
                    kind: CombatModifierKindView.terrain,
                    label: 'internal.defense',
                    target: CombatStatTargetView.defense,
                    delta: -1,
                  ),
                ],
              ),
            ),
            onCityConquestAction: null,
            onConfirm: () => fail('Unexpected command'),
          ),
        ),
      ),
    );
    expect(find.text('Why this forecast?'), findsOneWidget);
    expect(find.text('Attacker · technology: attack +2'), findsOneWidget);
    expect(find.text('Defender · terrain: defense -1'), findsOneWidget);
    expect(find.textContaining('internal.'), findsNothing);
    expect(find.textContaining('No modifiers'), findsNothing);
  });

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('city conquest choices fit $language phone at 200 percent', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final choices = <CityConquestActionView>[];
      var confirms = 0;
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: CombatPanel(
                  state: CombatState(
                    attackerUnitId: 'attacker',
                    defenderCoordinate: const (col: 1, row: 0),
                    preview: _preview(kind: CombatTargetKindView.city),
                  ),
                  onConfirm: () => confirms++,
                  onCityConquestAction: choices.add,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = tester.element(find.byType(CombatPanel)).aonwL10n;
      expect(
        find.text(
          '${l10n.turnText('combatTarget')}: ${l10n.cityText('title')}',
        ),
        findsOneWidget,
      );
      final destroy = find.text(l10n.turnText('combatDestroy'));
      await tester.ensureVisible(destroy);
      await tester.pumpAndSettle();
      await tester.tap(destroy);
      expect(choices, [CityConquestActionView.destroy]);
      expect(confirms, 0);
      final confirm = find.byKey(const ValueKey('confirm-combat'));
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      expect(confirm.hitTestable(), findsOneWidget);
      await tester.tap(confirm);
      expect(confirms, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'shows authoritative preview and dispatches one accessible attack',
    (tester) async {
      var confirms = 0;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: MediaQuery(
                data: const MediaQueryData(
                  textScaler: TextScaler.linear(2),
                  disableAnimations: true,
                ),
                child: CombatPanel(
                  state: CombatState(
                    attackerUnitId: 'attacker',
                    defenderCoordinate: const (col: 1, row: 0),
                    preview: _preview(),
                  ),
                  onConfirm: () => confirms += 1,
                  onCityConquestAction: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Combat'), findsOneWidget);
      expect(find.text('Target: Unit'), findsOneWidget);
      expect(find.textContaining('1, 0'), findsNothing);
      expect(find.textContaining('defender'), findsNothing);
      expect(find.text('Outgoing damage: 2–5'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-combat')));
      expect(confirms, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('keeps ordered result text when animations are disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: CombatPanel(
              state: CombatState(
                attackerUnitId: 'attacker',
                defenderCoordinate: const (col: 1, row: 0),
                lastExecution: CombatExecutionView(
                  defenderRetaliated: true,
                  revision: 1,
                  preview: _preview(),
                  outcome: const CombatOutcomeView(
                    attackerHitPoints: 9,
                    defenderHitPoints: 0,
                    attackerKilled: false,
                    defenderKilled: true,
                    defenderRetreat: null,
                    outgoingDamage: 4,
                    retaliationDamage: 1,
                  ),
                  events: const [
                    CombatEventKindView.unitAttacked,
                    CombatEventKindView.combatResolved,
                    CombatEventKindView.unitKilled,
                  ],
                ),
              ),
              onConfirm: () {},
              onCityConquestAction: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Unit attacked'), findsOneWidget);
    expect(find.text('Combat resolved'), findsOneWidget);
    expect(find.text('9/10'), findsOneWidget);
    expect(find.text('0/4'), findsOneWidget);
    expect(find.text('Outgoing damage: 4'), findsOneWidget);
    expect(find.text('Retaliation damage: 1'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Unit attacked')).dy,
      lessThan(tester.getTopLeft(find.text('Combat resolved')).dy),
    );
    expect(
      tester.getTopLeft(find.text('Combat resolved')).dy,
      lessThan(tester.getTopLeft(find.text('Unit defeated')).dy),
    );
    expect(find.text('Unit defeated'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('combat-result-semantics')))
          .label,
      contains('Combat resolved'),
    );
  });
}

CombatPreviewView _preview({
  List<CombatModifierView> attackerModifiers = const [],
  List<CombatModifierView> defenderModifiers = const [],
  CombatTargetKindView kind = CombatTargetKindView.unit,
}) => CombatPreviewView(
  stamp: const SessionStampView(
    revision: 0,
    stateDigest:
        'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
    mapHash: 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    rulesetHash:
        'cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc',
  ),
  attackerUnitId: 'attacker',
  defenderCoordinate: const (col: 1, row: 0),
  target: CombatTargetView(kind: kind, id: 'defender'),
  distance: 1,
  attacker: CombatStatsView(
    attack: 7,
    defense: 4,
    hitPoints: 10,
    range: 1,
    mobility: 4,
    modifiers: attackerModifiers,
  ),
  defender: CombatStatsView(
    attack: 3,
    defense: 5,
    hitPoints: 4,
    range: 1,
    mobility: 4,
    modifiers: defenderModifiers,
  ),
  outgoingDamageMin: 2,
  outgoingDamageMax: 5,
  retaliationDamageMin: 1,
  retaliationDamageMax: 3,
);
