import 'dart:io';

import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'queries selects and cancels research through the native engine session',
    () async {
      final gateway = EngineGameSessionGateway(assets: _FileAssetBundle());
      addTearDown(gateway.close);
      final scene = await gateway.load(MapAssetPaths.starter);

      final options = await gateway.researchOptions(
        expectedRevision: scene.player.stamp.revision,
      );
      expect(options.playerId, scene.player.actorPlayerId);
      final agriculture = options.options.singleWhere(
        (option) => option.technology == TechnologyIdView.agriculture,
      );
      expect(agriculture.era.name, 'foundation');
      expect(agriculture.unlocks.map((unlock) => unlock.target), [
        'farm',
        'riverFarm',
        'orchard',
      ]);
      final resources = agriculture.boosts.single as ResourceControlBoostView;
      expect(resources.resources.map((item) => item.name), ['wheat', 'rice']);
      expect(resources.discountBasisPoints, 2500);
      final storage = options.options.singleWhere(
        (option) => option.technology == TechnologyIdView.storage,
      );
      final fields = storage.boosts.single as ImprovementCountBoostView;
      expect((fields.improvement.name, fields.count), ('farm', 2));
      final army = options.options.singleWhere(
        (option) => option.technology == TechnologyIdView.militaryOrganization,
      );
      expect(army.era.name, 'expansion');
      expect((army.effects.single as ArmyCombatStatsBonusView).hitPoints, 1);
      final choices = options.options.where(
        (option) => option.availability == TechnologyAvailabilityView.available,
      );
      expect(
        options.recommendations.map((entry) => entry.technology),
        unorderedEquals(choices.map((option) => option.technology)),
      );
      for (final recommendation in options.recommendations) {
        final option = options.options.singleWhere(
          (option) => option.technology == recommendation.technology,
        );
        expect(option.availability, TechnologyAvailabilityView.available);
        expect(option.turnsRemaining, recommendation.turnsRemaining);
      }
      expect(options.options, hasLength(TechnologyIdView.values.length));
      expect(
        options.options.map((option) => option.technology),
        TechnologyIdView.values,
      );
      final available = options.options.firstWhere(
        (option) => option.availability == TechnologyAvailabilityView.available,
      );

      final selected = await gateway.selectTechnology(
        expectedRevision: options.stamp.revision,
        technology: available.technology,
      );
      expect(selected.accepted, isTrue);
      expect(selected.player?.stamp.revision, options.stamp.revision + 1);

      final cancelled = await gateway.cancelResearchSelection(
        expectedRevision: selected.player!.stamp.revision,
      );
      expect(cancelled.accepted, isTrue);
      expect(cancelled.player?.stamp.revision, selected.player!.stamp.revision);
      expect(
        cancelled.player?.stamp.stateDigest,
        selected.player!.stamp.stateDigest,
      );
      expect(
        cancelled.player?.research.activeTechnologyId,
        available.technology.name,
      );

      final refreshed = await gateway.researchOptions(
        expectedRevision: selected.player!.stamp.revision,
      );
      expect(refreshed.activeTechnology, available.technology);
      expect(
        refreshed.options
            .singleWhere((option) => option.technology == available.technology)
            .availability,
        TechnologyAvailabilityView.active,
      );
    },
  );
}

final class _FileAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}
