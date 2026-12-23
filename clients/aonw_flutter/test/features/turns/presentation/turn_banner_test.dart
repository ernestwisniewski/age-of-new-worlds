import 'package:aonw_flutter/features/turns/application/turn_presentation_queue.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';

void main() {
  testWidgets('one announcement, no input capture and one completion', (
    tester,
  ) async {
    var completions = 0;
    var taps = 0;
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
              ),
            ),
            TurnBanner(
              presentation: const TurnPresentation(turn: 7),
              duration: const Duration(milliseconds: 100),
              onFinished: () => completions += 1,
            ),
          ],
        ),
      ),
    );

    final banner = find.byKey(const ValueKey('turn-banner'));
    expect(banner, findsOneWidget);
    expect(find.bySemanticsLabel('TURN 7'), findsOneWidget);
    expect(find.bySemanticsLabel('7'), findsNothing);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(tester.getCenter(banner));
    expect(taps, 1);
    expect(completions, 0);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(completions, 1);
  });

  testWidgets('a newer turn retires an old banner without spending its timer', (
    tester,
  ) async {
    var completions = 0;
    Widget screen(int? turn, {bool superseded = false}) => LocalizedTestApp(
      home: TurnBanner(
        presentation: turn == null ? null : TurnPresentation(turn: turn),
        superseded: superseded,
        onFinished: () => completions++,
      ),
    );
    await tester.pumpWidget(screen(12));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(screen(12, superseded: true));
    await tester.pump(Duration.zero);
    expect(find.bySemanticsLabel('TURN 12'), findsNothing);
    expect(completions, 1);
    await tester.pumpWidget(screen(13));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(screen(13));
    expect(find.bySemanticsLabel('TURN 13'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(completions, 2);
    await tester.pumpWidget(screen(14));
    await tester.pumpWidget(screen(null));
    await tester.pump(const Duration(seconds: 3));
    expect(completions, 2);
    expect(find.byKey(const ValueKey('turn-banner')), findsNothing);
  });

  testWidgets('reduced motion keeps the Polish label clear of both HUD bars', (
    tester,
  ) async {
    const size = Size(568, 280);
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var completions = 0;
    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('pl'),
        home: MediaQuery(
          data: const MediaQueryData(
            size: size,
            padding: EdgeInsets.symmetric(vertical: 12),
            disableAnimations: true,
            highContrast: true,
            textScaler: TextScaler.linear(2),
          ),
          child: TurnBanner(
            presentation: const TurnPresentation(turn: 1234),
            onFinished: () => completions++,
          ),
        ),
      ),
    );
    final banner = find.byKey(const ValueKey('turn-banner'));
    expect(find.bySemanticsLabel('TURA 1234'), findsOneWidget);
    expect(find.text('TURA'), findsOneWidget);
    final rect = tester.getRect(banner);
    expect(rect.top, greaterThan(12 + 50));
    expect(rect.bottom, lessThan(size.height - 12 - 54));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(banner), rect);
    expect(completions, 0);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(completions, 1);
    expect(tester.takeException(), isNull);
  });
}
