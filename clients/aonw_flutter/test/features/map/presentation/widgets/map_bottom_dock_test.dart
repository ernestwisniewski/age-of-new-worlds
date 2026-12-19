import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/features/local_game/application/local_ai_turn_state.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_section.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';

void main() {
  setUpAll(() async {
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  for (final size in [
    const Size(320, 568),
    const Size(667, 375),
    const Size(1440, 900),
  ]) {
    for (final locale in ['en', 'pl', 'de']) {
      testWidgets('dock $size/$locale keeps CTA visible at 200% text', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var commands = 0;
        var contextActions = 0;
        await tester.pumpWidget(
          _screen(
            size: size,
            locale: locale,
            decisionOpen: true,
            onCommand: () => commands++,
            onContextAction: () => contextActions++,
          ),
        );
        await tester.pumpAndSettle();
        _expectGeometry(tester, size);
        final lastAction = find.byKey(const ValueKey('context-action-7'));
        await tester.ensureVisible(lastAction);
        await tester.pumpAndSettle();
        await tester.tap(lastAction);
        expect(contextActions, 1);
        _expectGeometry(tester, size);
        await tester.tap(find.byKey(const ValueKey('end-turn')));
        await tester.pumpAndSettle();
        expect(commands, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final size in [const Size(320, 568), const Size(667, 375)]) {
    for (final locale in ['pl', 'de']) {
      testWidgets('decision footer stays visible at $size/$locale 200%', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        var confirms = 0;
        var cancels = 0;
        await tester.pumpWidget(
          _screen(
            size: size,
            locale: locale,
            decisionOpen: true,
            decisionActions: SizedBox(
              key: const ValueKey('test-decision-footer'),
              width: double.infinity,
              child: AonwButton(
                key: const ValueKey('test-confirm'),
                label: locale == 'pl'
                    ? 'Potwierdź ulepszenie'
                    : 'Verbesserung bestätigen',
                onPressed: () => confirms++,
              ),
            ),
            decisionCancel: IconButton(
              key: const ValueKey('test-cancel'),
              tooltip: 'Cancel',
              onPressed: () => cancels++,
              icon: const Icon(Icons.close),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final footer = find.byKey(const ValueKey('test-decision-footer'));
        final confirm = find.byKey(const ValueKey('test-confirm'));
        final cancel = find.byKey(const ValueKey('test-cancel'));
        final position = tester.getRect(footer);
        _expectGeometry(tester, size);
        expect(
          tester
              .getRect(find.byKey(const ValueKey('map-selection-scroll')))
              .bottom,
          lessThanOrEqualTo(position.top),
        );
        expect(confirm.hitTestable(), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('context-action-7')),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(footer), position);
        await tester.tap(
          find.byKey(const ValueKey('toggle-selection-details')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('map-selection-scroll')),
          findsNothing,
        );
        expect(confirm.hitTestable(), findsOneWidget);
        expect(cancel.hitTestable(), findsOneWidget);
        await tester.tap(confirm);
        await tester.tap(cancel);
        expect(confirms, 1);
        expect(cancels, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final locale in ['pl', 'de']) {
    testWidgets('busy CTA keeps its complete $locale label in low landscape', (
      tester,
    ) async {
      const size = Size(667, 375);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _screen(size: size, locale: locale, decisionOpen: true, busy: true),
      );
      await tester.pumpAndSettle();
      _expectGeometry(tester, size);
      final label = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('end-turn')),
          matching: find.byType(Text),
        ),
      );
      expect(
        label.data,
        tester
            .element(find.byKey(const ValueKey('end-turn')))
            .aonwL10n
            .waitingTurnButtonLabel
            .toUpperCase(),
      );
      expect(label.maxLines, 1);
      expect(label.overflow, isNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'low landscape collapses details until expanded or preview opens',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(667, 375));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_screen());
      await tester.pumpAndSettle();
      final details = find.byKey(const ValueKey('map-selection-scroll'));
      final toggle = find.byKey(const ValueKey('toggle-selection-details'));
      expect(details, findsNothing);
      expect(tester.getSize(toggle).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(toggle).width, greaterThan(48));
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(details, findsOneWidget);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(details, findsNothing);
      await tester.pumpWidget(_screen(decisionOpen: true));
      await tester.pumpAndSettle();
      expect(details, findsOneWidget);
      _expectGeometry(tester, const Size(667, 375));
      await tester.pumpWidget(_screen());
      await tester.pumpAndSettle();
      expect(details, findsNothing);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      await tester.pumpWidget(_screen(decisionOpen: true));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_screen());
      await tester.pumpAndSettle();
      expect(details, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void _expectGeometry(WidgetTester tester, Size viewport) {
  final dock = tester.getRect(find.byKey(const ValueKey('map-bottom-dock')));
  final panel = tester.getRect(
    find.byKey(const ValueKey('map-selection-panel')),
  );
  final command = tester.getRect(find.byKey(const ValueKey('turn-hud')));
  final primary = find.byKey(const ValueKey('end-turn'));
  final primaryRect = tester.getRect(primary);
  final short = viewport.height < 520 && viewport.width > viewport.height;
  final horizontal = viewport.width >= 900 ? 16.0 : 10.0;
  final leftInset = 24 + (short ? 64 : horizontal);
  final rightInset = 12 + (short ? 8 : horizontal);
  expect(dock.left, greaterThanOrEqualTo(leftInset));
  expect(dock.right, lessThanOrEqualTo(viewport.width - rightInset));
  expect(
    dock.center.dx,
    closeTo((leftInset + viewport.width - rightInset) / 2, 0.01),
  );
  expect(dock.top, greaterThanOrEqualTo(short ? 128 : 160));
  expect(
    dock.bottom,
    lessThanOrEqualTo(viewport.height - 24 - (short ? 6 : 10)),
  );
  expect(panel.bottom, lessThanOrEqualTo(command.top - 8));
  expect(primaryRect.height, greaterThanOrEqualTo(48));
  expect(
    primaryRect.width,
    closeTo((short || viewport.width < 360 ? 96 : 136) * 2, 0.01),
  );
  expect(primary.hitTestable(), findsOneWidget);
  expect(primaryRect.left, greaterThanOrEqualTo(dock.left));
  expect(primaryRect.right, lessThanOrEqualTo(dock.right));
  expect(find.byKey(const ValueKey('next-turn-action')), findsNothing);
  final label = find.descendant(of: primary, matching: find.byType(Text));
  final paragraph = tester.renderObject<RenderParagraph>(label);
  expect(paragraph.didExceedMaxLines, isFalse);
  final painted = MatrixUtils.transformRect(
    paragraph.getTransformTo(null),
    Offset.zero & paragraph.size,
  );
  expect(painted.left, greaterThanOrEqualTo(primaryRect.left));
  expect(painted.right, lessThanOrEqualTo(primaryRect.right));
  expect(painted.top, greaterThanOrEqualTo(primaryRect.top));
  expect(painted.bottom, lessThanOrEqualTo(primaryRect.bottom));
}

Widget _screen({
  Size size = const Size(667, 375),
  String locale = 'en',
  bool decisionOpen = false,
  bool busy = false,
  Widget? decisionActions,
  Widget? decisionCancel,
  VoidCallback? onCommand,
  VoidCallback? onContextAction,
}) => LocalizedTestApp(
  locale: Locale(locale),
  theme: AonwTheme.dark,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        size: size,
        padding: const EdgeInsets.fromLTRB(24, 0, 12, 24),
        textScaler: const TextScaler.linear(2),
        disableAnimations: true,
      ),
      child: Scaffold(
        body: TurnPresentationOverlays(
          turn: _turn,
          turnMode: MatchTurnModeView.simultaneous,
          action: TurnActionState(inFlight: busy),
          onPrimaryAction: () async => onCommand?.call(),
          onNavigateTurn: (_) {},
          localAiTurn: const LocalAiTurnState.idle(),
          selection: MapSelectionSection(
            title: 'Kraków · Legio I · Commander',
            identity: 'commander-1',
            decisionOpen: decisionOpen,
            actions: decisionActions,
            headerAction: decisionCancel,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < 8; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: AonwButton(
                      key: ValueKey('context-action-$index'),
                      label: 'Action $index',
                      onPressed: onContextAction ?? () {},
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

final _turn = RecipientTurnView(
  canEndTurn: true,
  number: 8,
  ownState: RecipientTurnStateView.active,
  ownSubmitted: false,
  requiredSubmissionCount: 3,
  submittedCount: 2,
  pendingAction: null,
  outcome: GameOutcomeView(
    condition: GameOutcomeConditionView.ongoing,
    winnerPlayerId: null,
    scoreByPlayerId: const {},
  ),
);
