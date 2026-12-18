import 'dart:typed_data';

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_reference_bundle.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test('only matching research can reveal an authored strategic deposit', () {
    final player = testMapScene().player;
    ResearchOptionsView catalog({
      TechnologyAvailabilityView state = TechnologyAvailabilityView.unlocked,
      String? actor,
      SessionStampView? stamp,
    }) => ResearchOptionsView(
      stamp: stamp ?? player.stamp,
      playerId: actor ?? player.actorPlayerId,
      activeTechnology: null,
      scienceOverflow: 0,
      scienceYield: testResearchOptionsView().scienceYield,
      options: [
        ResearchOptionView(
          technology: TechnologyIdView.animalHusbandry,
          availability: state,
          era: PlayerTechnologyEraView.foundation,
          effectiveCost: 6,
          progress: 0,
          boostDiscountBasisPoints: 0,
          prerequisites: const [],
          blockedBy: const [],
          unlocks: const [
            TechnologyUnlockView(
              kind: TechnologyUnlockKindView.resourceVisibility,
              target: 'horses',
            ),
            TechnologyUnlockView(
              kind: TechnologyUnlockKindView.improvement,
              target: 'pasture',
            ),
          ],
        ),
      ],
    );
    for (final state in TechnologyAvailabilityView.values) {
      expect(
        hiddenMapResourcesFor(player, catalog(state: state)),
        state == TechnologyAvailabilityView.unlocked
            ? isEmpty
            : equals({MapResource.horses}),
      );
    }
    for (final stale in [
      null,
      catalog(actor: 'another-player'),
      catalog(stamp: testSessionStamp(revision: 1)),
      catalog(
        stamp: SessionStampView(
          revision: player.stamp.revision,
          stateDigest: 'd' * 64,
          mapHash: player.stamp.mapHash,
          rulesetHash: player.stamp.rulesetHash,
        ),
      ),
    ]) {
      final hidden = hiddenMapResourcesFor(player, stale);
      expect(hidden, contains(MapResource.horses));
      expect(hidden, isNot(contains(MapResource.wheat)));
    }
  });

  test('falls back from graphic to tile mode without a reference page', () {
    final scene = testMapScene();

    expect(_snapshot(scene.reference).effectiveViewMode, MapViewMode.tile);
    expect(
      _snapshot(scene.reference, requested: MapViewMode.tile).effectiveViewMode,
      MapViewMode.tile,
    );
  });

  test('keeps graphic mode when an authored reference page exists', () {
    final scene = testMapScene();
    final reference = MapReferenceBundle(
      mapId: scene.map.mapId,
      mapContentHash: scene.map.contentHash,
      worldWidth: scene.reference.worldWidth,
      worldHeight: scene.reference.worldHeight,
      pages: [
        MapReferencePage(
          file: 'page.png',
          bytes: Uint8List(0),
          pixelWidth: 1,
          pixelHeight: 1,
          destination: const (x: 0, y: 0, width: 1, height: 1),
        ),
      ],
    );

    expect(_snapshot(reference).effectiveViewMode, MapViewMode.graphic);
  });
}

MapRenderSnapshot _snapshot(
  MapReferenceBundle reference, {
  MapViewMode requested = MapViewMode.graphic,
}) {
  final scene = testMapScene();
  return MapRenderSnapshot(
    map: scene.map,
    interaction: MapInteractionState(viewMode: requested),
    reference: reference,
    player: scene.player,
  );
}
