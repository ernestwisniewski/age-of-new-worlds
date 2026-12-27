import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../empire/empire_stability_fixture.dart';

const _links = ('empire-stability-links', 'truce');
const _first = ('empire-stability-truce', 'first');
const _second = ('empire-stability-truce', 'second');

void main() {
  testWidgets('return from a draft to the expanded truce links', (
    tester,
  ) async {
    final (controller, session) = await _openStability(tester);
    await _tap(tester, _links);
    await _tap(tester, _second);
    await _tap(tester, 'return-to-empire');
    expect(find.byKey(const ValueKey(_second)).hitTestable(), findsOneWidget);
    expect(find.byType(DiplomacyPanel), findsNothing);
    expect((controller.state as GameSessionReady).empireOverview, isNotNull);
    expect(session.historyRequests.map((request) => request.$2), ['second']);
    expect(session.diplomacyCommandCalls, 0);
    expect(session.endTurnCalls, 0);
  });

  testWidgets('Empire opens a truce draft only for the chosen opponent', (
    tester,
  ) async {
    final (controller, session) = await _openStability(tester);
    final panel = find.byType(DiplomacyPanel);
    final amount = find.byKey(const ValueKey('diplomacy-amount'));
    await _tap(tester, _links);
    expect(find.byKey(const ValueKey(_first)), findsOneWidget);
    await _tap(tester, _second);

    expect((controller.state as GameSessionReady).empireOverview, isNull);
    expect(find.byKey(const ValueKey('close-empire')), findsNothing);
    final draft = tester.widget<DiplomacyPanel>(panel);
    expect(draft.initialTargetPlayerId, 'second');
    expect(draft.initialTruce, isTrue);
    expect(draft.initialTrade, isFalse);
    expect(find.text('Beata · War'), findsOneWidget);
    expect(find.text('Truce proposal'), findsOneWidget);
    expect(tester.widget<TextField>(amount).controller?.text, '0');
    expect(tester.widget<TextField>(amount).enabled, isTrue);
    expect(session.diplomacyCommandCalls, 0);

    await tester.enterText(amount, '9');
    await _tap(tester, 'close-diplomacy');
    expect(panel, findsNothing);
    await _tap(tester, 'open-diplomacy');
    final general = tester.widget<DiplomacyPanel>(panel);
    expect(general.initialTargetPlayerId, isNull);
    expect(general.initialTruce, isFalse);
    expect(general.initialTrade, isFalse);
    expect(find.text('Alex · War'), findsOneWidget);
    expect(find.text('Truce proposal'), findsOneWidget);
    expect(tester.widget<TextField>(amount).controller?.text, '0');
    expect(find.byKey(const ValueKey('return-to-empire')), findsNothing);
    expect(session.historyRequests.map((request) => request.$2), [
      'second',
      'first',
    ]);
    expect(session.diplomacyCommandCalls, 0);
    expect(session.endTurnCalls, 0);
  });

  testWidgets('a viewer sees war advice without negotiation links', (
    tester,
  ) async {
    final (_, session) = await _openStability(tester, viewer: true);
    for (final key in [_links, _first, _second]) {
      expect(find.byKey(ValueKey(key)), findsNothing);
    }
    expect(session.historyRequests, isEmpty);
    expect(session.diplomacyCommandCalls, 0);
  });
}

Future<void> _tap<T>(WidgetTester tester, T key) async {
  final target = find.byKey(ValueKey(key));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<(MapPresentationController, FakeGameSession)> _openStability(
  WidgetTester tester, {
  bool viewer = false,
}) async {
  final scene = testMapScene(cols: 8, rows: 6).withPlayer(_playerAtWar());
  final session = FakeGameSession.success(scene);
  final capabilities = testGameSessionCapabilities(session);
  final controller = MapPresentationController(
    capabilities: viewer ? capabilities.forViewer(map: session) : capabilities,
  );
  addTearDown(controller.dispose);
  const size = Size(1024, 768);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      home: MediaQuery(
        data: const MediaQueryData(size: size, disableAnimations: true),
        child: MapScreen(controller: controller),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, 'open-empire');
  await _tap(tester, ('empire-filter', 'stability'));
  expect(
    find.byKey(const ValueKey(('empire-stability-hint', 'war'))),
    findsOneWidget,
  );
  return (controller, session);
}

PlayerMapView _playerAtWar() {
  final base = stabilityPlayer();
  const opponents = [
    MatchParticipantView(
      id: 'first',
      name: 'Alex',
      colorValue: 0xff34639b,
      country: MatchParticipantCountryView.france,
      kind: MatchParticipantKindView.human,
    ),
    MatchParticipantView(
      id: 'second',
      name: 'Beata',
      colorValue: 0xff578348,
      country: MatchParticipantCountryView.greece,
      kind: MatchParticipantKindView.human,
    ),
  ];
  return PlayerMapView(
    actorPlayerId: base.actorPlayerId,
    stamp: base.stamp,
    turnMode: base.turnMode,
    participants: [...base.participants, ...opponents],
    fog: base.fog,
    economy: base.economy,
    research: base.research,
    victory: base.victory,
    turnView: base.turnView,
    cities: base.cities,
    units: base.units,
    diplomacy: DiplomacyView(
      relations: [
        for (final other in opponents)
          DiplomaticRelationView(
            counterpartPlayerId: other.id,
            status: DiplomaticRelationStatusView.war,
            relationScore: -60,
            statusExpiresOnTurn: null,
            lastChangedTurn: null,
            lastChangeReason: null,
          ),
      ],
      proposals: const [],
      messages: const [],
      resourceTradeAgreements: const [],
    ),
  );
}
