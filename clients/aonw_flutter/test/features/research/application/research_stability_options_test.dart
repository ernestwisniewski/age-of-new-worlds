import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_state.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  final player = testMapScene().player;
  final full = ResearchState(options: testResearchOptionsView());
  test('only order technologies are offered, in a stable order on ties', () {
    final rows = full.stabilityOptions(player);
    expect(rows.map((row) => row.technology), [
      TechnologyIdView.law,
      TechnologyIdView.civilService,
      TechnologyIdView.administration,
    ]);
    expect(rows.clear, throwsUnsupportedError);
  });

  test(
    'preserves active, locked and completed options and their requirements',
    () {
      final active = _option(
        TechnologyIdView.administration,
        TechnologyAvailabilityView.active,
      );
      final locked = _option(
        TechnologyIdView.law,
        TechnologyAvailabilityView.lockedByPrerequisites,
        prerequisites: const [TechnologyIdView.administration],
      );
      final available = _option(
        TechnologyIdView.civilService,
        TechnologyAvailabilityView.available,
      );
      final unlocked = _option(
        TechnologyIdView.civilService,
        TechnologyAvailabilityView.unlocked,
      );
      final blocked = _option(
        TechnologyIdView.law,
        TechnologyAvailabilityView.lockedByTechnology,
        blockedBy: const [TechnologyIdView.civilService],
      );
      expect(_state([active, locked, available]).stabilityOptions(player), [
        available,
        active,
        locked,
      ]);
      expect(_state([unlocked, blocked, active]).stabilityOptions(player), [
        active,
        blocked,
        unlocked,
      ]);
      expect(_state([locked]).stabilityOptions(player), [locked]);
    },
  );

  test(
    'omits links while loading, failed, unavailable or changing research',
    () {
      for (final state in [
        const ResearchState(),
        full.copyWith(loading: true),
        full.copyWith(
          failure: const ResearchFailureView(ResearchFailureCode.requestFailed),
        ),
        full.copyWith(inFlightTechnology: TechnologyIdView.law),
        full.copyWith(cancellingSelection: true),
        full.copyWith(requestedRevision: 1),
      ]) {
        expect(state.stabilityOptions(player), isEmpty);
      }
    },
  );

  test('never offers another player’s or a stale catalog', () {
    for (final other in [
      targetFeedbackPlayer(player, actorPlayerId: 'other'),
      targetFeedbackPlayer(player, stamp: testSessionStamp(revision: 1)),
      targetFeedbackPlayer(
        player,
        stamp: testSessionStamp(stateDigest: 'd' * 64),
      ),
      testMapScene(contentHash: 'e' * 64).player,
    ]) {
      expect(full.stabilityOptions(other), isEmpty);
    }
  });
}

ResearchState _state(List<ResearchOptionView> options) {
  final base = testResearchOptionsView();
  return ResearchState(
    options: ResearchOptionsView(
      stamp: base.stamp,
      playerId: base.playerId,
      scienceOverflow: 0,
      scienceYield: base.scienceYield,
      activeTechnology: options
          .where((row) => row.availability == TechnologyAvailabilityView.active)
          .firstOrNull
          ?.technology,
      options: options,
    ),
  );
}

ResearchOptionView _option(
  TechnologyIdView id,
  TechnologyAvailabilityView availability, {
  List<TechnologyIdView> prerequisites = const [],
  List<TechnologyIdView> blockedBy = const [],
}) => ResearchOptionView(
  technology: id,
  availability: availability,
  era: PlayerTechnologyEraView.specialization,
  effectiveCost: 20,
  progress: 5,
  boostDiscountBasisPoints: 0,
  prerequisites: prerequisites,
  blockedBy: blockedBy,
  unlocks: const [],
);
