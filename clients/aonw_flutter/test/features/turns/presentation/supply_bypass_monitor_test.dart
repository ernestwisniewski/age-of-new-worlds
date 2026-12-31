import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/supply_bypass_monitor.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/bypass_review_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  late SupplyBypassMonitor monitor;
  late Object session;
  late List<String> inspected;

  setUp(() {
    monitor = SupplyBypassMonitor();
    session = Object();
    inspected = [];
  });

  Future<List<BypassAlert>?> check(
    PlayerMapView player, {
    BypassReviewReasonView reason = BypassReviewReasonView.unsafe,
    Set<String>? resume,
    bool stale = false,
    void Function()? interrupt,
  }) => monitor.review(
    player,
    session: session,
    active: () => true,
    resume: resume,
    inspect: (id) async {
      inspected.add(id);
      interrupt?.call();
      return testBypassOptions(
        revision: stale ? 0 : player.stamp.revision,
        id: id,
        reason: reason,
      );
    },
  );

  test(
    'review only once per playable turn, including healthy orders',
    () async {
      expect(await check(_player(1, playable: false)), isEmpty);
      expect(await check(_player(1, actor: 'other')), isEmpty);
      expect(inspected, isEmpty);
      expect(
        await check(_player(1), reason: BypassReviewReasonView.onTrack),
        isEmpty,
      );
      expect(await check(_player(1, revision: 3)), isEmpty);
      final next = await check(
        _player(2),
        reason: BypassReviewReasonView.betterRoute,
      );
      expect(next!.single.alternative!.restoredUnits, 2);
      expect(inspected, ['crew', 'crew']);
      session = Object();
      expect((await check(_player(2)))!.single.reason, 'unsafe');
    },
  );

  test(
    'switching seats during a query discards results without consuming the review',
    () async {
      final active = _player(3);
      final alerts = await check(
        active,
        interrupt: () =>
            monitor.observe(_player(3, actor: 'other'), session: session),
      );
      expect(alerts, isNull);
      expect((await check(active))!.single.worker.id, 'crew');
      expect(inspected, ['crew', 'crew']);
    },
  );

  test(
    'completed, canceled and interrupted jobs have different outcomes',
    () async {
      monitor.observe(_player(1), session: session);
      expect(await check(_player(2, building: false, complete: true)), isEmpty);
      monitor.observe(_player(2, revision: 3), session: session);
      monitor.observe(
        _player(2, building: false, revision: 4),
        session: session,
      );
      expect(await check(_player(3, building: false)), isEmpty);
      monitor.observe(_player(3, revision: 5), session: session);
      final interrupted = (await check(_player(4, building: false)))!.single;
      expect(interrupted.interrupted, isTrue);
      expect(interrupted.review, isNull);
      expect(interrupted.alternative, isNull);
      expect(await check(_player(4, building: false)), isEmpty);
      expect(inspected, isEmpty);
    },
  );

  test(
    'a manual stop during a deferred review is not an interruption',
    () async {
      monitor.observe(_player(1), session: session);
      final canceled = _player(2, building: false, revision: 3);
      final response = await check(
        _player(2),
        interrupt: () => monitor.observe(canceled, session: session),
      );
      expect(response, isNull);
      expect(await check(canceled), isEmpty);
      expect(inspected, ['crew']);
    },
  );

  test('a finished endpoint alone cannot hide an earlier gap', () async {
    monitor.observe(_player(1), session: session);
    final alerts = await check(_player(2, building: false, endpointOnly: true));
    expect(alerts!.single.interrupted, isTrue);
  });

  test('a gap in observation cannot establish an interruption', () async {
    monitor.observe(_player(2), session: session);
    expect(await check(_player(4, building: false)), isEmpty);
    monitor.observe(_player(4), session: session);
    session = Object();
    expect(await check(_player(5, building: false)), isEmpty);
  });

  test('a stale response cannot enable actions or hide a warning', () async {
    final alert = (await check(_player(5), stale: true))!.single;
    expect(alert.reason, 'unverified');
    expect(alert.review, isNull);
    expect(alert.alternative, isNull);
  });

  test('mixed review refreshes only the outstanding workers', () async {
    expect(await check(_player(5, second: true)), hasLength(2));
    final resumed = await check(
      _player(5, second: true, revision: 6),
      resume: {'other-crew'},
    );
    expect(resumed!.single.worker.id, 'other-crew');
    expect(inspected, ['crew', 'other-crew', 'other-crew']);
  });

  test('each status has distinct copy in every supported language', () {
    for (final locale in AonwLocalizations.supportedLocales) {
      final strings = lookupAonwLocalizations(locale);
      final messages = {
        for (final reason in BypassReviewReasonView.values)
          strings.workerBypassReason(reason.name),
        strings.workerBypassReason('interrupted'),
        strings.workerBypassReason('unverified'),
      };
      expect(messages, hasLength(BypassReviewReasonView.values.length + 2));
      expect(messages, isNot(contains('')));
    }
  });
}

PlayerMapView _player(
  int turn, {
  int? revision,
  bool building = true,
  bool playable = true,
  bool complete = false,
  bool endpointOnly = false,
  bool second = false,
  String actor = 'preview-player',
}) => PlayerMapView.preview(
  actorPlayerId: actor,
  pendingAction: null,
  turn: turn,
  canEndTurn: playable,
  stamp: testSessionStamp(revision: revision ?? turn),
  units: [
    testBypassWorker(building: building),
    if (second) testBypassWorker(id: 'other-crew'),
  ],
  roads: [
    for (final hex in [
      if (complete) ...[(col: 0, row: 0), (col: 0, row: 1)],
      if (complete || endpointOnly) bypassTarget,
    ])
      RoadView(
        coordinate: hex,
        condition: TransportConditionView.operational,
        network: RoadNetworkStatusView.connected,
      ),
  ],
);
