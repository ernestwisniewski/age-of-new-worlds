import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_victory_view.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_details.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_pill.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_strip.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/resource_hud_test_host.dart';
import 'resource_test_fixture.dart';

void main() {
  testWidgets('map income shows direction, color and the signed forecast', (
    tester,
  ) async {
    final gold = find.byKey(const ValueKey('resource-gold'));
    for (final (income, label, color) in [
      (1, '▲ +1', AonwColorTokens.success),
      (-12, '▼ -12', AonwColorTokens.danger),
      (0, '', null),
    ]) {
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: AonwHudFrame(
              hasMenu: true,
              hasGuide: false,
              child: ResourceStrip(
                player: resourcePlayerFixture(treasury: 60, netPerTurn: income),
                open: null,
                onOpen: (_) {},
              ),
            ),
          ),
        ),
      );
      final texts = tester.widgetList<Text>(
        find.descendant(of: gold, matching: find.byType(Text)),
      );
      expect(texts.map((t) => t.data), ['60', if (income != 0) label]);
      if (income != 0) expect(texts.last.style?.color, color);
      expect(tester.takeException(), isNull);
    }
  });

  test('treasury warnings use exact signed 64-bit boundaries', () {
    const maximum = 0x7fffffffffffffff;
    const minimum = -maximum - 1;
    const none = TreasuryWarningView.none;
    const negative = TreasuryWarningView.negativeBalance;
    const deficit = TreasuryWarningView.deficitWithinThreeTurns;
    for (final (treasury, income, expected) in [
      (-1, 20, negative),
      (0, 0, none),
      (0, 1, none),
      (0, -1, deficit),
      (30, -10, none),
      (29, -10, deficit),
      (minimum, maximum, negative),
      (maximum, minimum, deficit),
      (maximum, maximum, none),
      (maximum, -3074457345618258602, none),
      (maximum, -3074457345618258603, deficit),
    ]) {
      final player = resourcePlayerFixture(
        treasury: treasury,
        netPerTurn: income,
      );
      expect(
        player.economy.forecast.treasuryWarning,
        expected,
        reason: 'treasury=$treasury, net=$income',
      );
    }
  });

  testWidgets('opening details preserves the scrolled warning pill', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: ResourceHudTestHost(
            player: resourcePlayerFixture(
              netPerTurn: -77,
              shortages: const [MapResource.oil],
              victory: resourceVictoryFixture(
                const VictoryStatusView(
                  kind: VictoryStatusKindView.score,
                  critical: true,
                  leaderPlayerId: 'player-1',
                ),
              ),
            ),
            sessionIdentity: 0,
          ),
        ),
      ),
    );
    final gold = find.byKey(const ValueKey('resource-gold'));
    await tester.ensureVisible(gold);
    await tester.pumpAndSettle();
    final before = tester.getRect(gold);
    await tester.tap(gold);
    await tester.pumpAndSettle();
    expect(tester.getRect(gold), before);
    expect(tester.getRect(gold).left, greaterThanOrEqualTo(8));
  });

  testWidgets(
    'the resource pill follows the current treasury and three-turn forecast',
    (tester) async {
      Future<void> show(int treasury, int netPerTurn) => tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: ResourceStrip(
              player: resourcePlayerFixture(
                treasury: treasury,
                netPerTurn: netPerTurn,
              ),
              open: null,
              onOpen: (_) {},
            ),
          ),
        ),
      );
      await show(30, -10);
      expect(
        tester
            .widget<ResourcePill>(find.byKey(const ValueKey('resource-gold')))
            .warning,
        isNull,
      );
      await show(29, -10);
      final pill = tester.widget<ResourcePill>(
        find.byKey(const ValueKey('resource-gold')),
      );
      expect(pill.warning, contains('three turns'));
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      await show(-1, 20);
      expect(
        tester
            .widget<ResourcePill>(find.byKey(const ValueKey('resource-gold')))
            .warning,
        contains('negative'),
      );
      await show(30, -10);
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    },
  );

  test(
    'breakdowns retain scarcity and every authoritative victory priority',
    () async {
      final l10n = await AonwLocalizations.delegate.load(const Locale('en'));
      for (final kind in VictoryStatusKindView.values) {
        final status = VictoryStatusView(
          kind: kind,
          critical: true,
          leaderPlayerId: 'player-1',
        );
        final player = resourcePlayerFixture(
          netPerTurn: -77,
          shortages: const [MapResource.oil, MapResource.aluminium],
          victory: resourceVictoryFixture(status),
        );
        final gold = resourceDetails(player, ResourcePopup.gold, l10n);
        expect(gold.first.value, contains('three turns'));
        final resources = resourceDetails(
          player,
          ResourcePopup.resources,
          l10n,
        );
        expect(
          resources.map((row) => row.value),
          containsAll(['Oil', 'Aluminium']),
        );
        final victory = resourceDetails(player, ResourcePopup.victory, l10n);
        expect(victory.first.value, isNot(contains('null')));
        expect(victory.any((row) => row.label == 'Warning'), isTrue);
      }
    },
  );

  for (final locale in AonwLocalizations.supportedLocales) {
    for (final size in [const Size(390, 844), const Size(844, 390)]) {
      testWidgets(
        'warning semantics fit ${locale.languageCode} $size at 200%',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final semantics = tester.ensureSemantics();
          final l10n = await AonwLocalizations.delegate.load(locale);
          await tester.pumpWidget(
            LocalizedTestApp(
              locale: locale,
              home: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  textScaler: const TextScaler.linear(2),
                ),
                child: Scaffold(
                  body: ResourceStrip(
                    player: resourcePlayerFixture(netPerTurn: -77),
                    open: null,
                    onOpen: (_) {},
                  ),
                ),
              ),
            ),
          );
          final gold = find.byKey(const ValueKey('resource-gold'));
          await tester.ensureVisible(gold);
          await tester.pumpAndSettle();
          expect(
            find.bySemanticsLabel(
              RegExp(
                RegExp.escape(l10n.resourceText('deficitWithinThreeTurns')),
              ),
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          expect(tester.binding.hasScheduledFrame, isFalse);
          semantics.dispose();
        },
      );
    }
  }
}
