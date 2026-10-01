import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import 'map_merchant_selection_fixture.dart';

void main() {
  for (final mode in MerchantSelectionMode.values) {
    test(
      'captured ${mode.name} entry opens locally without a command',
      () async {
        final h = MerchantSelectionFixture();
        addTearDown(h.controller.dispose);
        await h.load();
        final entry = _capture(h, mode);
        h.controller.startMerchantSelectionFromIntent(intent: entry);
        expect(h.intent.mode, mode);
        expect(h.intent.unitId, entry.unitId);
        expect(h.intent.queryCorrelationId, entry.queryCorrelationId);
        expect(h.logistics.commands, isEmpty);
        expect(h.movement.routeCalls, 0);
        expect(h.movement.moveCalls, 0);
      },
    );
  }

  test(
    'A-B-A rejects an entry even when a query reuses immutable options',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final entry = _capture(h);
      await h.select('merchant-b');
      h.controller.startMerchantSelectionFromIntent(intent: entry);
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      await h.select(merchantUnitId, entry.options);
      expect(h.options, same(entry.options));
      expect(
        h.ready.interaction.unitLogistics!.queryCorrelationId,
        isNot(entry.queryCorrelationId),
      );
      h.controller.startMerchantSelectionFromIntent(intent: entry);
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      h.controller.startMerchantSelectionFromIntent(intent: _capture(h));
      expect(h.intent.unitId, merchantUnitId);
      expect(h.logistics.commands, isEmpty);
    },
  );

  test(
    'same-stamp reload rejects a captured entry with reused options',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final entry = _capture(h);
      await h.controller.load();
      await h.select(merchantUnitId, entry.options);
      expect(h.options, same(entry.options));
      expect(_capture(h).scope, isNot(entry.scope));
      h.controller.startMerchantSelectionFromIntent(intent: entry);
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(h.logistics.commands, isEmpty);
    },
  );

  test('an idle entry cannot replace an already open mode', () async {
    final h = MerchantSelectionFixture();
    addTearDown(h.controller.dispose);
    await h.load();
    final route = _capture(h);
    final travel = _capture(h, MerchantSelectionMode.travelToCity);
    h.controller.startMerchantSelectionFromIntent(intent: route);
    final active = h.intent;
    h.controller.startMerchantSelectionFromIntent(intent: travel);
    h.controller.startMerchantSelectionFromIntent(intent: route);
    expect(h.intent, same(active));
    expect(h.logistics.commands, isEmpty);
  });

  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test(
      'recipient reload with changed $field rejects the old entry',
      () async {
        final h = MerchantSelectionFixture();
        addTearDown(h.controller.dispose);
        await h.load();
        final entry = _capture(h);
        h.mapSession.scene = h.scene.withPlayer(
          targetFeedbackPlayer(
            h.scene.player,
            stamp: _changedStamp(entry.stamp, field),
          ),
        );
        await h.load();
        h.controller.startMerchantSelectionFromIntent(intent: entry);
        expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
        expect(h.logistics.commands, isEmpty);
        h.controller.startMerchantSelectionFromIntent(intent: _capture(h));
        expect(h.intent.unitId, merchantUnitId);
      },
    );
  }

  test(
    'actor reload with repeated unit and stamp rejects the old entry',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      final entry = _capture(h);
      final scene = testMapScene(
        units: [
          testVisibleUnit(
            kind: VisibleUnitKind.merchant,
            ownerPlayerId: 'next-actor',
          ),
        ],
        cities: h.scene.player.cities,
      );
      h.mapSession.scene = scene.withPlayer(
        targetFeedbackPlayer(scene.player, actorPlayerId: 'next-actor'),
      );
      await h.load();
      h.controller.startMerchantSelectionFromIntent(intent: entry);
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      h.controller.startMerchantSelectionFromIntent(intent: _capture(h));
      expect(h.intent.actorPlayerId, 'next-actor');
      expect(h.logistics.commands, isEmpty);
    },
  );

  test(
    'capture requires the exact current options and an idle selection',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      expect(
        h.controller.captureMerchantSelectionStart(
          MerchantSelectionMode.tradeRoute,
          expectedOptions: merchantSelectionOptions(),
        ),
        isNull,
      );
      h.open();
      expect(
        h.controller.captureMerchantSelectionStart(
          MerchantSelectionMode.tradeRoute,
          expectedOptions: h.options,
        ),
        isNull,
      );
      expect(h.logistics.commands, isEmpty);
    },
  );
}

MerchantSelectionStartIntent _capture(
  MerchantSelectionFixture h, [
  MerchantSelectionMode mode = MerchantSelectionMode.tradeRoute,
]) => h.controller.captureMerchantSelectionStart(
  mode,
  expectedOptions: h.options,
)!;

SessionStampView _changedStamp(SessionStampView original, String field) =>
    SessionStampView(
      revision: original.revision + (field == 'revision' ? 1 : 0),
      stateDigest: field == 'stateDigest' ? 'd' * 64 : original.stateDigest,
      mapHash: field == 'mapHash' ? 'e' * 64 : original.mapHash,
      rulesetHash: field == 'rulesetHash' ? 'f' * 64 : original.rulesetHash,
    );
