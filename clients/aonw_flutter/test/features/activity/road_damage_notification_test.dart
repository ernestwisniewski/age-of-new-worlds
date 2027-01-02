import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/activity/application/road_damage_inbox.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_notification_host.dart';
import 'package:aonw_flutter/features/activity/presentation/road_damage_notification.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';

final _notice = find.byType(RoadDamageNotification);
final _dismiss = find.byKey(const ValueKey('road-damage-dismiss'));
Finder _focus(int col) =>
    find.byKey(ValueKey(('road-damage-focus', (col: col, row: 1))));

void main() {
  Finder field(int col) =>
      find.byKey(ValueKey(('improvement-damage-focus', (col: col, row: 1))));
  final dismissFields = find.byKey(
    const ValueKey('improvement-damage-dismiss'),
  );
  testWidgets(
    'a road and mine on one hex have independent acknowledgements across seats',
    (tester) async {
      final h = _Harness()..fields = [1];
      await tester.pumpWidget(h.screen());
      expect(field(9), findsNothing);
      await _tap(tester, field(1));
      expect(h.focused, [(col: 1, row: 1)]);
      expect(_focus(1), findsOneWidget);
      expect(field(1), findsNothing);
      h.actor = 'second';
      await tester.pumpWidget(h.screen());
      expect(field(1), findsOneWidget);
      h.actor = 'first';
      await tester.pumpWidget(h.screen());
      expect(field(1), findsNothing);
      h.fields = [];
      await tester.pumpWidget(h.screen());
      h.fields = [1];
      await tester.pumpWidget(h.screen());
      expect(field(1), findsOneWidget);
      await _tap(tester, _dismiss);
      expect(field(1), findsOneWidget);
      await _tap(tester, dismissFields);
      expect(field(1), findsNothing);
    },
  );
  testWidgets(
    'field alerts wait for active seat and fit the narrow Polish HUD',
    (tester) async {
      final h = _Harness()
        ..fields = [1, 2, 3, 4]
        ..damage = [];
      await tester.pumpWidget(h.screen(submitted: true));
      expect(dismissFields, findsNothing);
      await tester.pumpWidget(h.screen(defer: true));
      expect(dismissFields, findsNothing);
      await tester.pumpWidget(h.screen(width: 220, scale: 2, language: 'pl'));
      expect(field(4), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('improvement-damage-more')));
      await _tap(tester, field(4));
      expect(h.focused, [(col: 4, row: 1)]);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (language, width, scale) in [
    ('en', 440.0, 1.0),
    ('pl', 220.0, 2.0),
    ('de', 220.0, 2.0),
  ]) {
    testWidgets('one navigable group for owned damage at $width in $language', (
      tester,
    ) async {
      final h = _Harness()..damage = [1, 2, 3, 4, 4];
      await tester.pumpWidget(
        h.screen(width: width, scale: scale, language: language),
      );
      await tester.pumpAndSettle();
      expect(_notice, findsOneWidget);
      final l10n = tester.element(_notice).aonwL10n;
      expect(find.text(l10n.roadDamageCount(4)), findsOneWidget);
      expect(_focus(4), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('road-damage-more')));
      expect(_focus(9), findsNothing);
      for (final col in [4, 2, 1, 3]) {
        await _tap(tester, _focus(col));
        expect(h.focused.last, (col: col, row: 1));
        expect(_focus(col), findsNothing);
      }
      expect(h.focused, hasLength(4));
      expect(_notice, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'stopped field repairs reopen only their own alert and focus the crew',
    (tester) async {
      const site = (col: 1, row: 1);
      const origin = (col: 9, row: 1);
      final h = _Harness()..fields = [1];
      await tester.pumpWidget(h.screen());
      await _tap(tester, dismissFields);
      h.units = [
        testVisibleUnit(
          ownerPlayerId: h.actor,
          kind: VisibleUnitKind.worker,
          coordinate: origin,
          workerJob: const RoadConstructionJobView(
            target: origin,
            repairedImprovement: FieldImprovementKind.mine,
            path: [origin, site],
            remainingTurns: 2,
            totalTurns: 2,
          ),
        ),
      ];
      await tester.pumpWidget(h.screen());
      expect(field(1), findsNothing);
      expect(_focus(1), findsOneWidget);
      await _tap(tester, _dismiss);
      h.units = [
        testVisibleUnit(
          ownerPlayerId: h.actor,
          kind: VisibleUnitKind.worker,
          coordinate: origin,
          improvementRepairStop: const BypassStopView(
            endpoint: site,
            reason: BypassStopReasonView.enemyRange,
          ),
        ),
      ];
      await tester.pumpWidget(h.screen(scale: 2, width: 220, language: 'pl'));
      final crew = find.byKey(
        const ValueKey(('improvement-repair-worker', site)),
      );
      final l10n = tester.element(crew).aonwL10n;
      expect(
        find.textContaining(l10n.workerBypassStopReason('enemyRange')),
        findsOneWidget,
      );
      expect(_notice, findsNothing);
      await _tap(tester, crew);
      expect(h.focused, [origin]);
      expect(field(1), findsNothing);
      h.revision++;
      await tester.pumpWidget(h.screen());
      expect(field(1), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('active repair pauses alerts, a stopped repair reopens once', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await _tap(tester, _dismiss);
    const site = (col: 1, row: 1);
    VisibleUnitView crew({bool stopped = false}) => testVisibleUnit(
      kind: VisibleUnitKind.worker,
      ownerPlayerId: h.actor,
      coordinate: (col: 9, row: 1),
      workerJob: stopped
          ? null
          : const RoadConstructionJobView(
              target: site,
              remainingTurns: 1,
              totalTurns: 3,
              repair: true,
              path: [site],
            ),
      repairStop: stopped
          ? const BypassStopView(
              endpoint: site,
              reason: BypassStopReasonView.enemyRange,
            )
          : null,
    );
    h.units = [crew()];
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    h.units = [crew(stopped: true)];
    await tester.pumpWidget(h.screen(scale: 2, width: 220, language: 'pl'));
    final l10n = tester.element(_notice).aonwL10n;
    expect(
      find.textContaining(l10n.workerBypassStopReason('enemyRange')),
      findsOneWidget,
    );
    await _tap(tester, _dismiss);
    h.revision++;
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    h.units = [crew()];
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    h.units = [];
    await tester.pumpWidget(h.screen());
    expect(_notice, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('same-turn resync, repair and repeated damage at the same hex', (
    tester,
  ) async {
    final h = _Harness()..damage = [];
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    h.damage = [1];
    await tester.pumpWidget(h.screen());
    await _tap(tester, _dismiss);
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    h.revision++;
    h.damage = [1, 2];
    await tester.pumpWidget(h.screen());
    expect(_focus(1), findsNothing);
    expect(_focus(2), findsOneWidget);
    final stale = tester.widget<RoadDamageNotification>(_notice);
    h.damage = [];
    await tester.pumpWidget(h.screen(blocked: true));
    h.damage = [1, 2];
    await tester.pumpWidget(h.screen());
    stale.onFocus((col: 2, row: 1));
    await tester.pump();
    expect(h.focused, isEmpty);
    expect(_focus(1), findsOneWidget);
    expect(_focus(2), findsOneWidget);
    h.damage = [];
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
  });

  testWidgets('hot seat keeps acknowledgements private across turns', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await _tap(tester, _dismiss);
    h.actor = 'other';
    await tester.pumpWidget(h.screen(blocked: true));
    expect(_notice, findsNothing);
    await tester.pumpWidget(h.screen(defer: true));
    expect(_notice, findsNothing);
    await tester.pumpWidget(h.screen());
    expect(_focus(1), findsOneWidget);
    final stale = tester.widget<RoadDamageNotification>(_notice);
    h
      ..actor = 'first'
      ..turn = 2
      ..damage = [1, 3];
    await tester.pumpWidget(h.screen());
    stale.onDismiss();
    await tester.pump(const Duration(seconds: 30));
    expect(_focus(1), findsNothing);
    expect(_focus(3), findsOneWidget);
  });

  testWidgets('requires an active recipient and resets on load or rewind', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen(enabled: false));
    expect(_notice, findsNothing);
    await tester.pumpWidget(h.screen(submitted: true));
    expect(_notice, findsNothing);
    await tester.pumpWidget(h.screen(terminal: true));
    expect(_notice, findsNothing);
    await tester.pumpWidget(h.screen());
    await _tap(tester, _dismiss);
    h.revision++;
    await tester.pumpWidget(h.screen(blocked: true));
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    h.revision--;
    await tester.pumpWidget(h.screen());
    await _tap(tester, _dismiss);
    h.session = Object();
    await tester.pumpWidget(h.screen());
    expect(_notice, findsOneWidget);
  });

  testWidgets('temporarily removing the HUD preserves acknowledgements', (
    tester,
  ) async {
    final h = _Harness();
    await tester.pumpWidget(h.screen());
    await _tap(tester, _dismiss);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(h.screen());
    expect(_notice, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    h.damage = [];
    h.inbox.observe(h.session, h._player(false, false));
    h.damage = [1];
    await tester.pumpWidget(h.screen());
    expect(_notice, findsOneWidget);
  });
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

final class _Harness {
  final inbox = RoadDamageInbox();
  Object session = Object();
  String actor = 'first';
  int turn = 1;
  int revision = 2;
  List<VisibleUnitView> units = const [];
  List<int> damage = [1];
  List<int> fields = [];
  final focused = <MapHexCoordinate>[];

  Widget screen({
    bool blocked = false,
    bool defer = false,
    bool enabled = true,
    bool submitted = false,
    bool terminal = false,
    double width = 440,
    double scale = 1,
    String language = 'en',
  }) => LocalizedTestApp(
    locale: Locale(language),
    theme: AonwTheme.dark,
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(
          width: width,
          height: 190,
          child: ActivityNotificationHost(
            roadDamageInbox: inbox,
            session: session,
            player: _player(submitted, terminal),
            enabled: enabled,
            blocked: blocked,
            deferDisplay: defer,
            onFocus: focused.add,
            onPlanRepairs: () {},
            onHistory: () {},
            readLatest: () async => null,
          ),
        ),
      ),
    ),
  );

  PlayerMapView _player(bool submitted, bool terminal) {
    final preview = PlayerMapView.preview(
      actorPlayerId: actor,
      stamp: testSessionStamp(revision: revision),
      turn: turn,
      units: const [],
      pendingAction: null,
    );
    return PlayerMapView(
      actorPlayerId: actor,
      stamp: preview.stamp,
      participants: preview.participants,
      turnMode: MatchTurnModeView.simultaneous,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: const [],
        visibleHexes: const [(col: 9, row: 1)],
      ),
      economy: preview.economy,
      research: preview.research,
      victory: preview.victory,
      diplomacy: preview.diplomacy,
      units: units,
      turnView: RecipientTurnView(
        canEndTurn: !submitted,
        number: turn,
        ownState: RecipientTurnStateView.active,
        ownSubmitted: submitted,
        requiredSubmissionCount: 2,
        submittedCount: submitted ? 1 : 0,
        pendingAction: null,
        outcome: terminal
            ? GameOutcomeView(
                condition: GameOutcomeConditionView.draw,
                winnerPlayerId: null,
                scoreByPlayerId: const {},
              )
            : preview.turnView.outcome,
      ),
      fieldImprovements: [
        for (final col in fields)
          FieldImprovementView(
            coordinate: (col: col, row: 1),
            improvement: FieldImprovementKind.mine,
            ownedByRecipient: true,
            pillaged: true,
          ),
        const FieldImprovementView(
          coordinate: (col: 9, row: 1),
          improvement: FieldImprovementKind.farm,
          pillaged: true,
        ),
      ],
      roads: [
        for (final col in damage)
          RoadView(
            coordinate: (col: col, row: 1),
            condition: TransportConditionView.pillaged,
            ownedDamage: true,
          ),
        const RoadView(
          coordinate: (col: 9, row: 1),
          condition: TransportConditionView.pillaged,
        ),
      ],
    );
  }
}
