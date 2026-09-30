import 'package:aonw_flutter/features/artifacts/application/artifact_state.dart';
import 'package:aonw_flutter/features/artifacts/presentation/artifact_panel.dart';
import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('separate artifact trades fit $language phone at 200 percent', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final actions = <ArtifactActionView>[];
      await tester.pumpWidget(_app(language, actions.add));
      await tester.pumpAndSettle();
      final target = find.byKey(
        const ValueKey(('artifact-trade-target', 'second-artifact')),
      );
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final dropdown = tester.widget<DropdownButton<String>>(
        find.descendant(
          of: target,
          matching: find.byType(DropdownButton<String>),
        ),
      );
      final option = dropdown.items!.last.child as Text;
      await tester.tap(find.text(option.data!).last);
      await tester.pumpAndSettle();
      final gold = find.byKey(
        const ValueKey(('artifact-trade-gold', 'second-artifact')),
      );
      await tester.ensureVisible(gold);
      await tester.pumpAndSettle();
      await tester.enterText(gold, '17');
      final trade = find.byKey(
        const ValueKey(('trade-artifact', 'second-artifact')),
      );
      await tester.ensureVisible(trade);
      await tester.pumpAndSettle();
      expect(trade.hitTestable(), findsOneWidget);
      await tester.tap(trade);
      final action = actions.single as TradeArtifactActionView;
      expect(action.offeredArtifactId, 'second-artifact');
      expect(action.offeredGold, 17);
      expect(action.targetPlayerId, 'second-player');
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _app(String language, ValueChanged<ArtifactActionView> onAction) {
  final city = testCityView(center: (col: 0, row: 0));
  const artifacts = [
    WorldArtifactView(
      id: 'first-artifact',
      kind: WorldArtifactKindView.ancientImperialCrown,
      location: StoredArtifactLocationView('preview-city'),
    ),
    WorldArtifactView(
      id: 'second-artifact',
      kind: WorldArtifactKindView.templeReliquary,
      location: StoredArtifactLocationView('preview-city'),
    ),
  ];
  return LocalizedTestApp(
    locale: Locale(language),
    home: Scaffold(
      body: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: ArtifactPanel(
            state: const ArtifactState(),
            player: testMapScene(
              cities: [city],
              artifacts: artifacts,
              diplomaticCounterpartPlayerIds: const [
                'first-player',
                'second-player',
              ],
            ).player,
            coordinate: city.center,
            unit: null,
            city: city,
            onAction: onAction,
          ),
        ),
      ),
    ),
  );
}
