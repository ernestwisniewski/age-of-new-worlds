import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_map_assets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolves all packaged maps for each participating player', () {
    expect(LocalGameCatalog.entries, hasLength(5));
    for (final entry in LocalGameCatalog.entries) {
      for (final playerId in entry.participantIds) {
        final assets = multiplayerMapAssets(
          mapId: entry.mapId,
          rulesetId: entry.rulesetId,
          playerId: playerId,
        )!;
        expect(assets.document, entry.assets.document);
        expect(assets.bundleManifest, entry.assets.bundleManifest);
        expect(assets.scenarioDocument, entry.assets.scenarioDocument);
        expect(assets.actorPlayerId, playerId);
      }
    }
  });

  test('rejects unknown maps, rulesets and player seats', () {
    for (final (mapId, rulesetId, playerId) in [
      ('../dravonia', 'aonw-standard', 'player-1'),
      ('dravonia', 'unknown', 'player-1'),
      ('terenos', 'aonw-standard', 'player-4'),
      ('aonw2_starter', 'aonw-standard', 'preview-player'),
    ]) {
      expect(
        multiplayerMapAssets(
          mapId: mapId,
          rulesetId: rulesetId,
          playerId: playerId,
        ),
        isNull,
      );
    }
  });
}
