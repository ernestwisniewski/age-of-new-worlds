import 'dart:async';

import 'package:aonw_flutter/features/empire/application/empire_overview_session_port.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_workflow.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_handoff_state.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/map_test_fixture.dart';

void main() {
  test(
    'inspection and close preserve selection, route and targeting',
    () async {
      final h = _Harness();
      final interaction = MapInteractionState(
        selectedUnitId: 'preview-commander',
        selected: (col: 0, row: 0),
        moveTargeting: true,
        route: testRoutePlanView(),
      );
      h.state = h.ready.withInteraction(interaction);
      final request = h.inspect();
      expect(h.ready.empireOverview, isA<EmpireOverviewLoading>());
      h.complete(0);
      await request;
      expect(h.ready.empireOverview, isA<EmpireOverviewReady>());
      expect(h.ready.interaction, same(interaction));
      h.close();
      expect(h.ready.empireOverview, isNull);
      expect(h.ready.interaction, same(interaction));
    },
  );

  test(
    'a later request wins and close or dispose discards late responses',
    () async {
      final h = _Harness();
      final first = h.inspect();
      final second = h.inspect();
      h.complete(1);
      await second;
      final latest = h.state;
      h.complete(0);
      await first;
      expect(h.state, same(latest));
      for (final dispose in [false, true]) {
        for (final failure in [false, true]) {
          final h = _Harness();
          final request = h.inspect();
          if (dispose) {
            h.disposed = true;
          } else {
            h.close();
          }
          final before = h.state;
          if (failure) {
            h.pending.single.completeError(StateError('late'));
          } else {
            h.complete(0);
          }
          await request;
          expect(h.state, same(before));
          expect(h.diagnostics, isEmpty);
        }
      }
    },
  );

  test(
    'all stamp components, recipient, map and handoff invalidate private census',
    () async {
      for (final next in [
        _player(actor: 'other'),
        _player(revision: 1),
        _player(digest: 'd' * 64),
        _player(map: 'd' * 64),
        _player(rules: 'd' * 64),
      ]) {
        final h = _Harness();
        final request = h.inspect();
        h.state = h.ready.withRecipient(next);
        h.complete(0);
        await request;
        expect(h.ready.empireOverview, isNull);
        final loaded = EmpireOverviewReady(testEmpireOverview(h.scene.player));
        final original = GameSessionReady.initial(
          h.scene,
        ).withEmpireOverview(loaded);
        expect(original.withRecipient(next).empireOverview, isNull);
        expect(
          original.withRecipient(h.scene.player).empireOverview,
          same(loaded),
        );
      }
      for (final handoff in [false, true]) {
        final h = _Harness();
        final request = h.inspect();
        h.state = handoff
            ? h.ready.withLocalHandoff(
                const LocalHandoffState.switching(
                  playerId: 'other',
                  playerName: 'Other',
                ),
              )
            : GameSessionReady.initial(testMapScene(mapId: 'other'));
        h.complete(0);
        await request;
        expect(h.ready.empireOverview, isNull);
      }
    },
  );

  test('bad fingerprint fails closed and retry can recover', () async {
    final h = _Harness();
    final request = h.inspect();
    h.pending.single.complete(testEmpireOverview(_player(revision: 1)));
    await request;
    expect(
      (h.ready.empireOverview as EmpireOverviewFailure).code,
      EmpireOverviewFailureCode.responseIncompatible,
    );
    final retry = h.inspect();
    h.complete(1);
    await retry;
    expect(h.ready.empireOverview, isA<EmpireOverviewReady>());
  });

  test(
    'resync replaces the same recipient but rejects a foreign recipient',
    () async {
      for (final foreign in [false, true]) {
        final h = _Harness();
        final request = h.inspect();
        final next = _player(
          actor: foreign ? 'other' : 'preview-player',
          revision: 1,
        );
        h.pending.single.completeError(
          EmpireOverviewSessionException(
            code: 'recipient_resynchronized',
            message: 'resync',
            resyncedPlayer: next,
          ),
        );
        await request;
        if (foreign) {
          expect(h.ready.recipient, same(h.scene.player));
          expect(h.ready.empireOverview, isA<EmpireOverviewFailure>());
        } else {
          expect(h.ready.recipient, same(next));
          expect(h.ready.empireOverview, isNull);
        }
      }
    },
  );
}

final class _Harness {
  _Harness() {
    state = GameSessionReady.initial(scene);
    workflow = EmpireOverviewWorkflow(
      session: FakeEmpireOverviewSession(
        player: scene.player,
        onInspect: (_) {
          final c = Completer<EmpireOverviewView>();
          pending.add(c);
          return c.future;
        },
      ),
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
  }
  final scene = testMapScene();
  late GameSessionState state;
  late final EmpireOverviewWorkflow workflow;
  final pending = <Completer<EmpireOverviewView>>[];
  final diagnostics = <String>[];
  var disposed = false;
  GameSessionReady get ready => state as GameSessionReady;
  Future<void> inspect() => workflow.inspect(
    readState: () => state,
    publish: (value) => state = value,
    isDisposed: () => disposed,
  );
  void close() =>
      workflow.close(readState: () => state, publish: (value) => state = value);
  void complete(int index) =>
      pending[index].complete(testEmpireOverview(scene.player));
}

PlayerMapView _player({
  String actor = 'preview-player',
  int revision = 0,
  String? digest,
  String? map,
  String? rules,
}) => PlayerMapView.preview(
  actorPlayerId: actor,
  turn: 1,
  pendingAction: null,
  units: const [],
  stamp: SessionStampView(
    revision: revision,
    stateDigest: digest ?? 'b' * 64,
    mapHash: map ?? 'a' * 64,
    rulesetHash: rules ?? 'c' * 64,
  ),
);
