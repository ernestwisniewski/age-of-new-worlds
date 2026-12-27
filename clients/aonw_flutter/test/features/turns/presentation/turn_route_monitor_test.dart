import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/stored_unit_route_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_route_monitor.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import '../../map/presentation/widgets/map_withdrawal_fixture.dart';

const _origin = (col: 0, row: 0);
const _stop = (col: 2, row: 0);
const _city = (col: 3, row: 1);
const _enemy = (col: 2, row: 1);
const _target = (col: 6, row: 0);
const _defaultTurns = [1, 2, 2, 3, 3, 3, 3];

void main() {
  for (final merchant in [true, false]) {
    final unit = _traveler(merchant: merchant);
    test('checks real stops on a ${merchant ? "trade" : "queued"} route', () {
      final player = _player([unit], due: 10, threats: [_stop, _target]);
      final risk = turnRouteRisks(player).single;
      expect(risk.unit, same(unit));
      expect(risk.promise, (
        city: 'Berlin',
        due: 10,
        turn: 9,
        destination: false,
      ));
      expect(risk.threatTurn, 9);
      expect(turnRouteRisks(_player([unit], due: 11)), isEmpty);
      final crossing = _traveler(
        merchant: merchant,
        turns: [1, 2, 2, 2, 2, 2, 2],
      );
      expect(turnRouteRisks(_player([crossing], threats: [_stop])), isEmpty);
    });

    test(
      'a visible hostile can cover a ${merchant ? "trade" : "queued"} destination without a promise',
      () {
        final player = _player([unit], due: null, threats: [_target]);
        expect(player.diplomacy.messages, isEmpty);
        final risk = turnRouteRisks(player).single;
        expect(risk.threatTurn, 10);
        expect(risk.promise, isNull);
        final peaceful = _player(
          [unit],
          due: null,
          threats: [_target],
          war: false,
        );
        expect(turnRouteRisks(peaceful), isEmpty);
      },
    );
  }

  test('a later destination in the same zone takes priority over a stop', () {
    final unit = _traveler(turns: [1, 2, 2, 3, 3], length: 5);
    expect(turnRouteRisks(_player([unit], due: 10)).single.promise, (
      city: 'Berlin',
      due: 10,
      turn: 10,
      destination: true,
    ));
  });

  test('a final destination can be occupied until a later deadline', () {
    final player = _player([
      _traveler(turns: [1, 1, 1], length: 3),
    ], due: 20);
    expect(turnRouteRisks(player).single.promise, (
      city: 'Berlin',
      due: 20,
      turn: 8,
      destination: true,
    ));
  });

  test(
    'checks later legs but skips traversed merchant history and the origin',
    () {
      final past = _traveler(
        merchant: true,
        current: 4,
        turns: [0, 0, 0, 0, 1, 2, 2],
      );
      final player = _player([past], threats: [_stop, past.coordinate]);
      expect(turnRouteRisks(player), isEmpty);
      final future = _traveler(turns: [1, 2, 2, 3, 3, 4, 4]);
      final later = _player([future], due: 11);
      expect(turnRouteRisks(later).single.promise?.turn, 10);
    },
  );

  test('a hidden unit, stop, city or attacker cannot reveal a warning', () {
    final traveler = _traveler();
    for (final hidden in [_origin, _stop, _city, _enemy]) {
      final player = _player(
        [traveler],
        due: hidden == _enemy ? null : 9,
        threats: hidden == _city ? [] : [_stop],
        hidden: hidden,
      );
      expect(turnRouteRisks(player), isEmpty, reason: 'hidden $hidden');
    }
    expect(turnRouteRisks(_player([_traveler(owner: 'foreign')])), isEmpty);
  });

  test(
    'orders with stale coordinates, missing turns or malformed timing are ignored',
    () {
      for (final unit in [
        _traveler(current: 1),
        _traveler(turns: []),
        _traveler(turns: [1, 2, 2, 4, 4, 4, 4]),
        _traveler(turns: [1, 2, 2, 1, 2, 2, 2]),
        _traveler(turns: [2, 2, 2, 2, 2, 2, 2]),
        _traveler(turns: [1, 2, 2, 3, 3, 3]),
      ]) {
        expect(turnRouteRisks(_player([unit], threats: [_target])), isEmpty);
      }
    },
  );

  test('stacked units keep distinct alerts in order of urgency', () {
    final later = _traveler(
      id: 'trade',
      merchant: true,
      turns: [1, 2, 2, 2, 2, 2, 2],
    );
    final urgent = _traveler(id: 'guard', turns: [1, 1, 1, 2, 2, 2, 2]);
    final risks = turnRouteRisks(
      _player([later, urgent], threats: [_target, _stop]),
    );
    expect(risks.map((risk) => risk.unit.id), ['guard', 'trade']);
    expect(() => risks.clear(), throwsUnsupportedError);
  });

  group('start of turn', () {
    final traveler = _traveler();
    late TurnRouteMonitor monitor;
    final session = Object();
    setUp(() => monitor = TurnRouteMonitor());
    List<TurnRouteRisk> review(PlayerMapView player) =>
        monitor.review(player, session: session);

    test('reviews once per playable turn even when the revision changes', () {
      expect(review(_player([traveler])), hasLength(1));
      expect(
        review(_player([traveler], revision: 3, threats: [_stop])),
        isEmpty,
      );
      expect(review(_player([traveler], turn: 9)), isEmpty);
      expect(review(_player([traveler], turn: 8, threats: [_target])), isEmpty);
      expect(
        review(_player([traveler], turn: 10, threats: [_target])),
        hasLength(1),
      );
      expect(
        review(_player([traveler], turn: 11, threats: [_target])),
        isEmpty,
      );
    });

    test('warns again when safe becomes risky or a deadline slips', () {
      List<TurnRouteRisk> check(int turn) =>
          review(_player([traveler], turn: turn, due: 11));
      expect(check(8), isEmpty);
      expect(check(9), hasLength(1));
      expect(check(10), hasLength(1));
      expect(check(11), isEmpty);
      expect(review(_player([], turn: 12)), isEmpty);
      expect(check(13), hasLength(1));
    });

    test('a different destination or order kind triggers a fresh review', () {
      expect(review(_player([traveler])), hasLength(1));
      final changed = _traveler(turns: [..._defaultTurns, 3], length: 8);
      expect(review(_player([changed], turn: 9)), hasLength(1));
      expect(
        review(_player([_traveler(merchant: true)], turn: 10)),
        hasLength(1),
      );
    });

    test(
      'isolates hot-seat actors and clears all history on a new session',
      () {
        final first = _player([traveler]);
        final second = _player([_traveler(owner: 'two')], actor: 'two');
        expect(review(first), hasLength(1));
        expect(review(second), hasLength(1));
        expect(review(first), isEmpty);
        expect(monitor.review(first, session: Object()), hasLength(1));
      },
    );

    test('inactive snapshots never consume the next playable review', () {
      for (final player in [
        _player([traveler], submitted: true),
        _player([traveler], state: null),
        _player([traveler], state: RecipientTurnStateView.finished),
        _player([traveler], terminal: true),
      ]) {
        expect(review(player), isEmpty);
      }
      expect(review(_player([traveler])), hasLength(1));
    });
  });
}

VisibleUnitView _traveler({
  String id = 'traveler',
  String owner = 'preview-player',
  bool merchant = false,
  int current = 0,
  int length = 7,
  List<int> turns = _defaultTurns,
}) {
  final steps = [
    for (var index = 0; index < length; index++)
      MovementStepView(
        coordinate: (col: index, row: 0),
        enterCostUnits: index == 0 ? 0 : 1,
        cumulativeCostUnits: index,
      ),
  ];
  final route = StoredUnitRouteView(
    kind: merchant ? StoredUnitRouteKind.merchant : StoredUnitRouteKind.queued,
    target: steps.last.coordinate,
    steps: steps,
    stepTurns: turns,
    roadStepIndices: const [],
    originCityId: merchant ? 'start' : null,
    destinationCityId: merchant ? 'end' : null,
  );
  return VisibleUnitView(
    id: id,
    ownerPlayerId: owner,
    name: id,
    coordinate: steps[current].coordinate,
    kind: merchant ? VisibleUnitKind.merchant : VisibleUnitKind.warrior,
    movementUnits: 0,
    posture: VisibleUnitPosture.active,
    queuedRoute: merchant ? null : route,
    merchantRoute: merchant ? route : null,
  );
}

PlayerMapView _player(
  List<VisibleUnitView> units, {
  String actor = 'preview-player',
  int turn = 8,
  int revision = 0,
  int? due = 9,
  List<MapHexCoordinate> threats = const [],
  MapHexCoordinate? hidden,
  bool war = true,
  bool submitted = false,
  RecipientTurnStateView? state = RecipientTurnStateView.active,
  bool terminal = false,
}) {
  final player = promisedWithdrawal(
    PlayerMapView.preview(
      actorPlayerId: actor,
      stamp: testSessionStamp(revision: revision),
      turn: turn,
      pendingAction: null,
      units: [
        ...units,
        testVisibleUnit(
          id: 'enemy',
          ownerPlayerId: 'other',
          coordinate: _enemy,
          threatenedHexes: threats,
        ),
      ],
    ),
    due: due ?? 9,
    status: war
        ? DiplomaticRelationStatusView.war
        : DiplomaticRelationStatusView.neutral,
  );
  const known = [_origin, _stop, _city, _enemy, _target];
  return PlayerMapView(
    actorPlayerId: actor,
    stamp: player.stamp,
    turnMode: player.turnMode,
    participants: player.participants,
    fog: hidden == null
        ? player.fog
        : MapFogView(
            enabled: true,
            discoveredHexes: known,
            visibleHexes: known.where((hex) => hex != hidden).toList(),
          ),
    economy: player.economy,
    research: player.research,
    victory: player.victory,
    turnView: RecipientTurnView(
      canEndTurn: true,
      number: turn,
      ownState: state,
      ownSubmitted: submitted,
      requiredSubmissionCount: 1,
      submittedCount: submitted ? 1 : 0,
      pendingAction: null,
      outcome: terminal
          ? GameOutcomeView(
              condition: GameOutcomeConditionView.draw,
              winnerPlayerId: null,
              scoreByPlayerId: const {},
            )
          : player.turnView.outcome,
    ),
    diplomacy: due == null
        ? DiplomacyView(
            relations: player.diplomacy.relations,
            messages: const [],
            proposals: const [],
            resourceTradeAgreements: const [],
          )
        : player.diplomacy,
    units: player.units,
    cities: player.cities,
  );
}
