import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/aonw_tokens.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import 'map_attack_toolbar_fixture.dart';
import 'map_construction_decision_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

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

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('$locale route actions fit a narrow card at 200%', (
      tester,
    ) async {
      final fixture = SelectionToolbarFixture(ToolbarSelectionSample.soldier);
      await fixture.pump(
        tester,
        hasMenu: true,
        size: const Size(320, 600),
        locale: locale,
        textScale: 2,
      );
      fixture.controller.select((col: 1, row: 0));
      await tester.pumpAndSettle();
      final l10n = lookupAonwLocalizations(locale);
      expect(find.text(l10n.moveTurnCost(1)), findsOneWidget);
      expect(find.text(l10n.routeSummary('2', '1')), findsOneWidget);
      _expectPair(tester, 'confirm-move', l10n.confirmMove);
      tester.view.physicalSize = const Size(568, 320);
      await tester.pumpAndSettle();
      _expectPair(tester, 'confirm-move', l10n.confirmMove);
      await tester.tap(_cancel);
      await tester.pumpAndSettle();
      expect(fixture.ready.interaction.route, isNull);
      expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$locale worker keeps the selected improvement on the action', (
      tester,
    ) async {
      final fixture = ConstructionDecisionFixture(founding: false);
      await _pump(tester, fixture.controller, locale);
      fixture.controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      fixture.controller.setWorkerActionsOpen(true);
      await tester.pumpAndSettle();
      expect(_cancel.hitTestable(), findsOneWidget);
      expect(_key('worker-improvement-confirm'), findsNothing);
      fixture.controller.previewWorkerImprovement(
        'preview-commander',
        FieldImprovementKind.farm,
      );
      await tester.pumpAndSettle();
      final l10n = lookupAonwLocalizations(locale);
      const key = 'worker-improvement-confirm';
      final label =
          '${l10n.workerText('confirmImprovement')} · ${l10n.presentationName('farm')}';
      _expectPair(tester, key, label);
      await _landscape(tester);
      _expectPair(tester, key, label);
      expect(fixture.session.workerCommandCalls, 0);
      await tester.tap(_key(key));
      await tester.pumpAndSettle();
      expect(fixture.session.workerCommandCalls, 1);
      final order =
          fixture.session.lastWorkerAction
              as ConfirmWorkerImprovementActionView;
      expect(order.improvement, FieldImprovementKind.farm);
      expect(order.unitId, 'preview-commander');
      expect(tester.takeException(), isNull);
    });
  }

  _combatTests();
}

void _combatTests() {
  testWidgets(
    'attack targeting has a single neutral exit before the forecast',
    (tester) async {
      final fixture = AttackToolbarFixture();
      await _pump(tester, fixture.controller, const Locale('pl'));
      fixture.controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      await fixture.start(tester);
      final exit = _key('cancel-attack-targeting');
      expect(tester.widget<OutlinedButton>(exit).onPressed, isNotNull);
      expect(tester.getSemantics(exit).label, 'Przerwij atak');
      expect(tester.getSize(exit).height, greaterThanOrEqualTo(48));
      expect(_cancel, findsNothing);
      expect(_key('confirm-combat'), findsNothing);
      await _landscape(tester);
      expect(exit.hitTestable(), findsOneWidget);
      await tester.tap(exit);
      await tester.pumpAndSettle();
      expect(fixture.ready.interaction.attackTargeting, isNull);
      expect(fixture.session.combatAttackCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final city in [false, true]) {
    testWidgets('a direct attack shows the chosen action for city=$city', (
      tester,
    ) async {
      final fixture = AttackToolbarFixture(city: city);
      await _pump(tester, fixture.controller, const Locale('pl'));
      fixture.controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      fixture.controller.select((col: 1, row: 0));
      await tester.pumpAndSettle();
      expect(_key('combat-preview-modal'), findsNothing);
      final label = city ? 'Przejmij miasto' : 'Potwierdź atak';
      _expectPair(tester, 'confirm-combat', label);
      await _landscape(tester);
      _expectPair(tester, 'confirm-combat', label);
      if (city) {
        fixture.controller.setCityConquestAction(
          CityConquestActionView.destroy,
        );
        await tester.pumpAndSettle();
        _expectPair(
          tester,
          'confirm-combat',
          'Zniszcz miasto',
          destructive: true,
        );
      }
      expect(fixture.session.combatAttackCalls, 0);
      await tester.tap(_key('confirm-combat'));
      await tester.pumpAndSettle();
      expect(fixture.session.combatAttackCalls, 1);
      expect(
        fixture.session.lastCombatAttack!.cityConquestAction,
        city ? CityConquestActionView.destroy : CityConquestActionView.capture,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Finder _key(String value) => find.byKey(ValueKey(value));
final _cancel = _key('cancel-map-decision');

Future<void> _landscape(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(568, 320));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void _expectPair(
  WidgetTester tester,
  String key,
  String label, {
  bool destructive = false,
}) {
  final confirm = _key(key);
  final l10n = tester.element(confirm).aonwL10n;
  final row = _key('map-selection-actions');
  for (final button in [_cancel, confirm]) {
    expect(button.hitTestable(), findsOneWidget);
    expect(find.descendant(of: row, matching: button), findsOneWidget);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
  }
  expect(tester.getSemantics(_cancel).label, l10n.cancelDialog);
  expect(tester.getSemantics(confirm).label, label);
  expect(
    tester.getTopLeft(confirm) - tester.getTopRight(_cancel),
    const Offset(8, 0),
  );
  expect(
    tester.getSize(confirm).width,
    greaterThan(tester.getSize(_cancel).width),
  );
  final style = tester.widget<FilledButton>(confirm).style!;
  expect(
    style.backgroundColor!.resolve({}),
    destructive ? AonwColorTokens.danger : AonwMapStyle.gold,
  );
  final caption = find.descendant(of: confirm, matching: find.text(label));
  final text = tester.renderObject<RenderParagraph>(caption);
  expect(text.didExceedMaxLines, isFalse);
  final fontSize = tester.widget<Text>(caption).style!.fontSize!;
  final renderedSize = MatrixUtils.transformRect(
    text.getTransformTo(null),
    Rect.fromLTWH(0, 0, 1, text.textScaler.scale(fontSize)),
  );
  expect(renderedSize.height, greaterThanOrEqualTo(12));
  final painted = MatrixUtils.transformRect(
    text.getTransformTo(null),
    Offset.zero & text.size,
  );
  expect(
    tester.getRect(confirm).inflate(0.01).contains(painted.topLeft),
    isTrue,
  );
  expect(
    tester.getRect(confirm).inflate(0.01).contains(painted.bottomRight),
    isTrue,
  );
  expect(tester.takeException(), isNull);
}

Future<void> _pump(
  WidgetTester tester,
  MapPresentationController controller,
  Locale locale,
) async {
  addTearDown(controller.dispose);
  await tester.binding.setSurfaceSize(const Size(320, 600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    LocalizedTestApp(
      locale: locale,
      theme: AonwTheme.dark,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: MapScreen(
              controller: controller,
              onReturnToMenu: () {},
              onOpenSettings: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
