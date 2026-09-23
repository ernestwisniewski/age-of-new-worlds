part of 'objective_overlay_test.dart';

void objectiveProgressTests() {
  for (final language in ['en', 'pl', 'fr', 'de', 'es', 'nl']) {
    testWidgets('objective progress uses disclosed facts in $language', (
      tester,
    ) async {
      Future<void> show(List<MapObjectiveProgressView> progress) =>
          tester.pumpWidget(
            LocalizedTestApp(
              locale: Locale(language),
              home: Scaffold(
                body: ObjectiveOverlay(
                  guidance: VictoryGuidanceView.empty,
                  objectives: const [
                    MapObjectiveView(
                      id: 'holy-site-1',
                      type: MapObjectiveType.holySite,
                      coordinate: (col: 2, row: 3),
                      requiredHoldTurns: 4,
                      victoryPoints: 7,
                      goldPerTurn: 2,
                    ),
                  ],
                  progress: progress,
                  playerNames: const {'player-2': 'Aleksandra'},
                  outcome: _ongoing(),
                  open: true,
                  onOpenChanged: (_) {},
                ),
              ),
            ),
          );
      await show(const [
        MapObjectiveProgressView(
          status: MapObjectiveStatusView.holding,
          objectiveId: 'holy-site-1',
          controllerPlayerId: 'player-2',
          holdTurns: 9,
        ),
      ]);
      final copy = tester.element(find.byType(ObjectiveOverlay)).aonwL10n;
      expect(
        find.textContaining(copy.objectiveControlProgress('Aleksandra', 9, 4)),
        findsOneWidget,
        reason: 'presentation must not cap authoritative hold turns',
      );
      for (final status in [
        MapObjectiveStatusView.neutral,
        MapObjectiveStatusView.contested,
      ]) {
        await show([
          MapObjectiveProgressView(
            status: status,
            objectiveId: 'holy-site-1',
            controllerPlayerId: null,
            holdTurns: 0,
          ),
        ]);
        expect(find.text(copy.objectiveStatus(status.name)), findsOneWidget);
        expect(find.textContaining('Aleksandra'), findsNothing);
      }
      await show(const [
        MapObjectiveProgressView(
          status: MapObjectiveStatusView.completed,
          objectiveId: 'holy-site-1',
          controllerPlayerId: 'player-2',
          holdTurns: 9,
        ),
      ]);
      expect(
        find.textContaining(copy.objectiveStatus('completed')),
        findsOneWidget,
      );
      await show(const [
        MapObjectiveProgressView(
          status: MapObjectiveStatusView.unknown,
          objectiveId: 'holy-site-1',
          controllerPlayerId: null,
          holdTurns: 999,
        ),
      ]);
      expect(find.text(copy.objectiveControlUnknown), findsOneWidget);
      expect(find.textContaining('Aleksandra'), findsNothing);
      expect(find.textContaining('999'), findsNothing);
      await show(const [
        MapObjectiveProgressView(
          status: MapObjectiveStatusView.holding,
          objectiveId: 'another-objective',
          controllerPlayerId: 'player-2',
          holdTurns: 5,
        ),
      ]);
      expect(
        find.byKey(const ValueKey(('objective-progress', 'holy-site-1'))),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
