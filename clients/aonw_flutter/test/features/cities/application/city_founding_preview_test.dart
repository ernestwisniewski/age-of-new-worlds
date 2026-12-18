import 'dart:async';

import 'package:aonw_flutter/features/cities/application/city_session_port.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/cities/application/city_workflow.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

const _unit = 'preview-commander';
const _hex = (col: 1, row: 0);

void main() {
  test('a rejected preview preserves the territory and allows retry', () async {
    final h = _FoundingSession();
    await h.open();
    h.toggle();
    h.toggle();
    h.confirm();
    expect(h.requests, hasLength(2));
    expect(h.commands, isEmpty);
    expect(h.city.loading, isTrue);
    expect(h.city.foundingSelection, [_hex]);
    h.requests.last.completeError(
      const CitySessionException(
        code: 'invalid_session_protocol',
        message: 'stale',
      ),
    );
    await pumpEventQueue();
    expect(h.city.failure?.code, CityFailureCode.responseIncompatible);
    expect(h.city.loading, isFalse);
    expect(h.city.foundingSelection, [_hex]);

    h.toggle();
    h.requests.last.complete(testCityFoundingOptionsView());
    await pumpEventQueue();
    expect(h.city.foundingSelection, isEmpty);
    expect(h.city.failure, isNull);
    h.confirm();
    expect(h.commands, isEmpty);
  });

  test(
    'a complete selection still needs affirmative command eligibility',
    () async {
      final h = _FoundingSession();
      await h.open(allowed: false);
      h.confirm();
      expect(h.commands, isEmpty);
      expect(h.city.commandPending, isFalse);
    },
  );

  for (final change in ['actor', 'revision', 'digest']) {
    test('a change of $change invalidates an outstanding toggle', () async {
      final h = _FoundingSession();
      await h.open();
      h.toggle();
      h.replaceRecipient(change);
      final latest = h.state;
      h.requests.last.complete(testCityFoundingOptionsView());
      await pumpEventQueue();
      expect(h.state, same(latest));
      expect(h.state.interaction.city, isNull);
      h.confirm();
      expect(h.commands, isEmpty);
    });
  }

  test('a reentrant change during publication blocks dispatch', () async {
    final h = _FoundingSession();
    await h.open();
    h.confirm(onPending: () => h.replaceRecipient('digest'));
    expect(h.commands, isEmpty);
    expect(h.state.interaction.city, isNull);
  });

  test('a late command result cannot replace another recipient', () async {
    final h = _FoundingSession();
    await h.open();
    h.confirm();
    h.confirm();
    expect(h.commands, hasLength(1));
    final player = h.state.recipient;
    h.replaceRecipient('actor');
    final latest = h.state;
    h.commands.single.complete(CityCommandResultView.accepted(player: player));
    await pumpEventQueue();
    expect(h.state, same(latest));
  });
}

final class _FoundingSession implements CitySessionPort {
  _FoundingSession() {
    final ready = GameSessionReady.initial(
      testMapScene(units: [testVisibleUnit()]),
    );
    state = ready.withInteraction(
      ready.interaction.copyWith(
        selected: const (col: 0, row: 0),
        selectedUnitId: _unit,
      ),
    );
  }
  late GameSessionReady state;
  CityState get city => state.interaction.city!;
  final requests = <Completer<CityFoundingOptionsView>>[];
  final commands = <Completer<CityCommandResultView>>[];
  late final workflow = CityWorkflow(
    session: this,
    diagnosticReporter: (code, error, stack) => fail('$code $error'),
  );

  Future<void> open({bool allowed = true}) async {
    workflow.openFounding(
      founderUnitId: _unit,
      readState: () => state,
      publish: (next) => state = next,
      isDisposed: () => false,
    );
    requests.single.complete(
      testCityFoundingOptionsView(
        selectedControlledHexes: const [_hex],
        canConfirm: allowed,
      ),
    );
    await pumpEventQueue();
    expect(city.loading, isFalse);
  }

  void toggle() => workflow.toggleFoundingHex(
    coordinate: _hex,
    readState: () => state,
    publish: (next) => state = next,
    isDisposed: () => false,
  );

  void confirm({void Function()? onPending}) => workflow.confirmFounding(
    readState: () => state,
    publish: (next) {
      state = next;
      if (city.commandPending) onPending?.call();
    },
    isDisposed: () => false,
  );

  void replaceRecipient(String change) {
    final player = PlayerMapView.preview(
      actorPlayerId: change == 'actor'
          ? 'other'
          : state.recipient.actorPlayerId,
      stamp: testSessionStamp(
        revision: change == 'revision' ? 1 : 0,
        stateDigest: change == 'digest' ? 'f' * 64 : null,
      ),
      turn: 1,
      pendingAction: null,
      units: [testVisibleUnit()],
    );
    state = state.withRecipient(player);
  }

  @override
  Future<CityFoundingOptionsView> cityFoundingOptions({
    required int expectedRevision,
    required String founderUnitId,
    List<MapHexCoordinate>? selectedControlledHexes,
    MapHexCoordinate? toggle,
  }) {
    expect(expectedRevision, 0);
    expect(founderUnitId, _unit);
    expect(selectedControlledHexes, requests.isEmpty ? isNull : equals([_hex]));
    expect(toggle, requests.isEmpty ? null : _hex);
    final request = Completer<CityFoundingOptionsView>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<CityCommandResultView> executeCityAction({
    required int expectedRevision,
    required CityActionView action,
  }) {
    expect((action as FoundCityActionView).controlledHexes, [_hex]);
    final result = Completer<CityCommandResultView>();
    commands.add(result);
    return result.future;
  }

  @override
  Future<CityInspectionView> inspectCity({
    required int expectedRevision,
    required String cityId,
  }) => throw UnsupportedError('No inspection in founding mode.');
}
