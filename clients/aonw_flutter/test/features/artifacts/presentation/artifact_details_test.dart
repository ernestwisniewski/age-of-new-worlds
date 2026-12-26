import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/artifacts/presentation/artifact_copy.dart';
import 'package:aonw_flutter/features/artifacts/presentation/artifact_details.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/hex_inspection_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import '../../resources/presentation/resource_test_fixture.dart';

const _coordinate = (col: 2, row: 1);
const _artifact = WorldArtifactView(
  id: 'secret-id',
  kind: WorldArtifactKindView.templeReliquary,
  location: ExcavationArtifactLocationView(
    unitId: 'private-unit',
    coordinate: _coordinate,
    remainingTurns: 1,
  ),
);

void main() {
  testWidgets('the collection and hold goals come from the recipient', (
    tester,
  ) async {
    final player = resourcePlayerFixture(victory: _victory);
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: ArtifactDetails(artifact: _artifact, player: player),
        ),
      ),
    );
    expect(find.textContaining('2/4'), findsOneWidget);
    expect(find.textContaining('1/3 turns'), findsOneWidget);
    expect(find.textContaining('1 turn remaining'), findsOneWidget);
    expect(find.textContaining('2, 1'), findsNothing);
    expect(find.text('+1 food and +1 defense'), findsOneWidget);
    final copy = ArtifactCopy.of(tester.element(find.byType(ArtifactDetails)));
    expect(
      copy.location(const StoredArtifactLocationView('private-city'), player),
      'Stored in Unknown city',
    );
    expect(
      copy.location(const CarriedArtifactLocationView('private-unit'), player),
      'Carried by Unknown unit',
    );
  });

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('artifact popover fits 200% in short landscape in $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(568, 320);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      var closed = false;
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          theme: AonwTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(568, 320),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: Stack(
                children: [
                  HexInspectionOverlay(
                    state: const ArtifactInspectionReady(
                      _coordinate,
                      _artifact,
                    ),
                    scene: testMapScene(artifacts: const [_artifact]),
                    anchor: null,
                    onClose: () => closed = true,
                    onRetry: () => fail('read only'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final l10n = tester.element(find.byType(ArtifactDetails)).aonwL10n;
      for (final kind in WorldArtifactKindView.values) {
        expect(l10n.artifactDescription(kind.name), isNotEmpty);
        expect(l10n.artifactStorageBonus(kind.name), isNotEmpty);
      }
      expect(find.text(l10n.gameOutcomeExhibition), findsNothing);
      expect(find.textContaining('private-unit'), findsNothing);
      expect(find.textContaining('secret-id'), findsNothing);
      final bonus = find.text(l10n.artifactStorageBonus('templeReliquary'));
      await tester.ensureVisible(bonus);
      await tester.pumpAndSettle();
      expect(bonus.hitTestable(), findsOneWidget);
      final close = find.byKey(const ValueKey('close-hex-inspection'));
      await tester.ensureVisible(close);
      await tester.pumpAndSettle();
      await tester.tap(close);
      expect(closed, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}

final _victory = PlayerVictoryView(
  guidance: VictoryGuidanceView.empty,
  status: VictoryStatusView.empty,
  conquestEnabled: true,
  dominationEnabled: false,
  dominationRequiredControlPercent: 60,
  dominationRequiredHoldTurns: 5,
  culturalEnabled: true,
  culturalRequiredArtifacts: 4,
  culturalRequiredHoldTurns: 3,
  scoreFallbackEnabled: false,
  turnLimit: null,
  remainingTurns: null,
  scoreByPlayerId: const {},
  domination: const [],
  ownCultural: const CulturalVictoryProgressView(
    uniqueStoredArtifacts: 2,
    holdTurns: 1,
  ),
  mapObjectives: const [],
);
