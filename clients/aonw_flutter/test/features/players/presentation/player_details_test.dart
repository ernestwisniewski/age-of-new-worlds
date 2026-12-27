import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/players/presentation/player_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'player_test_fixture.dart';

void main() {
  testWidgets('contact shows public relations and shared progress only', (
    tester,
  ) async {
    final player = playersFixture(submitted: true, statusExpiresOnTurn: 12);
    await tester.pumpWidget(_details(player, 'two'));
    expect(find.text('Relations: 10'), findsOneWidget);
    expect(find.text('Expires on turn 12'), findsOneWidget);
    expect(find.text('Turn status is private'), findsOneWidget);
    expect(find.text('Submitted'), findsNothing);
    expect(find.text('Turn 8'), findsOneWidget);
    expect(find.text('Ready: 2 of 3'), findsOneWidget);
    final progress = find.byType(LinearProgressIndicator);
    expect(tester.widget<LinearProgressIndicator>(progress).value, 2 / 3);

    await tester.pumpWidget(_details(player, 'three'));
    expect(find.text('No diplomatic contact'), findsOneWidget);
    expect(find.text('Relations: 10'), findsNothing);
    expect(find.text('Expires on turn 12'), findsNothing);

    await tester.pumpWidget(_details(player, 'one'));
    expect(find.text('Submitted'), findsOneWidget);
    expect(find.text('Turn status is private'), findsNothing);
    expect(find.text('Ready: 2 of 3'), findsOneWidget);
  });

  testWidgets('traditional turns omit simultaneous submission progress', (
    tester,
  ) async {
    final player = playersFixture(turnMode: MatchTurnModeView.sequential);
    await tester.pumpWidget(_details(player, 'one'));
    expect(find.text('Turn 8'), findsOneWidget);
    expect(find.text('Traditional'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Ready: 2 of 3'), findsNothing);
  });

  for (final size in [const Size(320, 568), const Size(568, 320)]) {
    testWidgets('enlarged player card scrolls below fixed close at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      String? target;
      var closed = false;
      await tester.pumpWidget(
        _details(
          playersFixture(statusExpiresOnTurn: 12),
          'two',
          size: size,
          onClose: () => closed = true,
          onDiplomacy: (value) => target = value,
        ),
      );
      await tester.pumpAndSettle();
      final close = find.byKey(const ValueKey('close-player-details'));
      final open = find.byKey(const ValueKey('player-open-diplomacy'));
      final progress = find.byType(LinearProgressIndicator);
      final initial = tester.getRect(close);
      expect(initial.shortestSide, greaterThanOrEqualTo(48));
      expect(tester.widget<IconButton>(close).autofocus, isTrue);
      final name = find.descendant(
        of: find.byKey(const ValueKey('player-details-two')),
        matching: find.text('Éléonore'),
      );
      expect(tester.getSemantics(name), isSemantics(isHeader: true));
      expect(tester.widget<Text>(name).maxLines, 2);
      await tester.ensureVisible(progress);
      await tester.pumpAndSettle();
      expect(tester.getRect(progress).bottom, lessThan(size.height));
      expect(tester.getRect(close), initial);
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      expect(target, 'two');
      await tester.tap(close);
      expect(closed, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _details(
  PlayerMapView player,
  String selected, {
  Size? size,
  VoidCallback? onClose,
  ValueChanged<String>? onDiplomacy,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  locale: size == null ? const Locale('en') : const Locale('de'),
  home: MediaQuery(
    data: MediaQueryData(
      size: size ?? const Size(800, 600),
      textScaler: size == null ? TextScaler.noScaling : TextScaler.linear(2),
    ),
    child: Scaffold(
      body: PlayerOverlay(
        player: player,
        online: true,
        selectedId: selected,
        onSelect: (_) {},
        onClose: onClose ?? () {},
        onDiplomacy: onDiplomacy,
      ),
    ),
  ),
);
