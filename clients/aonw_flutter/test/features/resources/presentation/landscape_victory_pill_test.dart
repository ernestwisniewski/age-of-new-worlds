import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_icon.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_pill.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'resource_test_fixture.dart';

void main() {
  testWidgets('domination shows control, leader and threshold by orientation', (
    tester,
  ) async {
    final pill = find.byKey(const ValueKey('resource-victory'));
    final player = resourcePlayerFixture(
      participants: const [
        MatchParticipantView(
          id: 'player-1',
          name: 'Ewa',
          colorValue: 0xff9b3838,
          country: MatchParticipantCountryView.poland,
          kind: MatchParticipantKindView.human,
        ),
      ],
      victory: resourceVictoryFixture(
        const VictoryStatusView(
          kind: VictoryStatusKindView.domination,
          critical: false,
          leaderPlayerId: 'player-1',
        ),
      ),
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final (size, label) in const [
      (Size(390, 844), '54%'),
      (Size(768, 1024), '54%'),
      (Size(480, 320), 'DOM 54%'),
      (Size(1024, 768), 'DOM 54% · EWA / 60%'),
      (Size(1440, 900), 'DOM 54% · EWA / 60%'),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: AonwHudFrame(
              hasMenu: true,
              hasGuide: false,
              child: Align(
                alignment: Alignment.topRight,
                child: ResourceStrip(
                  player: player,
                  open: null,
                  onOpen: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.widget<ResourcePill>(pill).value, label, reason: '$size');
      expect(
        find.descendant(of: pill, matching: find.byType(AonwToolbarIcon)),
        size.width > size.height ? findsOneWidget : findsNothing,
      );
      expect(tester.getSize(pill).height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    }
  });
}
