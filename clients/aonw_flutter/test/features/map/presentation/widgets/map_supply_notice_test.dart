import 'package:aonw_flutter/design_system/widgets/aonw_hud_surface.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_supply_notice.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';

final _session = Object();
const _notice = ValueKey('map-supply-notice');

void main() {
  testWidgets('groups only changes to surviving controlled units', (
    tester,
  ) async {
    await _show(tester, 1, {
      'a': true,
      'b': false,
      'c': true,
      'removed': true,
    }, foreign: true);
    expect(find.byKey(_notice), findsNothing);
    await _show(tester, 2, {'a': false, 'b': true, 'c': false, 'new': true});
    expect(find.text('Supply lost · 2'), findsOneWidget);
    expect(find.text('Supply restored · 1'), findsOneWidget);
    final surface = tester.widget<AonwHudSurface>(find.byKey(_notice));
    expect(surface.liveRegion, isTrue);
    expect(surface.semanticLabel, 'Supply lost · 2\nSupply restored · 1');
    await tester.pump(const Duration(seconds: 5));
    expect(find.byKey(_notice), findsNothing);
  });

  testWidgets('ignores repeated revisions, spawns and removals', (
    tester,
  ) async {
    await _show(tester, 1, {'guard': true});
    await _show(tester, 1, {'guard': false});
    expect(find.byKey(_notice), findsNothing);
    await _show(tester, 2, {'guard': true, 'new': true});
    await _show(tester, 3, {'new': true});
    expect(find.byKey(_notice), findsNothing);
  });

  testWidgets('defers net changes and drops removed units during a banner', (
    tester,
  ) async {
    await _show(tester, 1, {'a': true, 'b': true, 'c': false});
    await _show(tester, 2, {'a': false, 'b': false, 'c': true}, blocked: true);
    await _show(tester, 3, {'a': true, 'c': true}, blocked: true);
    await tester.pump(const Duration(seconds: 8));
    expect(find.byKey(_notice), findsNothing);
    await _show(tester, 3, {'a': true, 'c': true});
    expect(find.text('Supply restored · 1'), findsOneWidget);
    expect(find.textContaining('lost'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await _show(tester, 3, {'a': true, 'c': true});
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(_notice), findsNothing);
  });

  for (final reason in ['session', 'actor', 'map', 'rollback', 'handoff']) {
    testWidgets('discards pending announcements on $reason', (tester) async {
      await _show(tester, 4, {'guard': true});
      await _show(tester, 5, {'guard': false}, blocked: true);
      final session = reason == 'session' ? Object() : _session;
      final actor = reason == 'actor' ? 'other' : 'owner';
      final map = reason == 'map' ? 'second' : 'first';
      final revision = reason == 'rollback' ? 3 : 6;
      await _show(
        tester,
        revision,
        {'guard': false},
        session: session,
        actor: actor,
        map: map,
        reset: reason == 'handoff',
      );
      expect(find.byKey(_notice), findsNothing);
      await _show(
        tester,
        revision + 1,
        {'guard': false},
        session: session,
        actor: actor,
        map: map,
      );
      expect(find.byKey(_notice), findsNothing);
    });
  }

  testWidgets('a visible notice releases map input and is disposed safely', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var taps = 0;
    await _show(tester, 1, {'a': true, 'b': false});
    await _show(
      tester,
      2,
      {'a': false, 'b': true},
      scale: 2,
      onTap: () => taps++,
    );
    expect(tester.takeException(), isNull);
    await tester.tapAt(tester.getCenter(find.byKey(_notice)));
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });
}

Future<void> _show(
  WidgetTester tester,
  int revision,
  Map<String, bool> supply, {
  Object? session,
  String actor = 'owner',
  String map = 'first',
  bool blocked = false,
  bool reset = false,
  bool foreign = false,
  double scale = 1,
  VoidCallback? onTap,
}) async {
  final player = PlayerMapView.preview(
    actorPlayerId: actor,
    stamp: SessionStampView(
      revision: revision,
      stateDigest: 'rev-$revision',
      mapHash: map,
      rulesetHash: 'rules',
    ),
    turn: 1,
    pendingAction: null,
    units: [
      for (final entry in supply.entries) _unit(entry.key, actor, entry.value),
      _unit('foreign-unit', 'foreign', foreign),
    ],
  );
  await tester.pumpWidget(
    LocalizedTestApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData.fromView(
            tester.view,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap),
              MapSupplyNotice(
                player: player,
                session: session ?? _session,
                blocked: blocked,
                reset: reset,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

VisibleUnitView _unit(String id, String owner, bool supply) => VisibleUnitView(
  id: id,
  ownerPlayerId: owner,
  kind: VisibleUnitKind.warrior,
  name: id,
  coordinate: (col: 0, row: 0),
  movementUnits: 1,
  posture: VisibleUnitPosture.active,
  hasArmySupply: supply,
);
