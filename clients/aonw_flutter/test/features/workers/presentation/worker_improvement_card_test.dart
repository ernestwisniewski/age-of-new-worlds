import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_sprite_thumbnail.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/presentation/worker_panel.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

const _farm = FieldImprovementKind.farm;
const _mine = FieldImprovementKind.mine;
const _blocked = ValueKey('worker-blocked-improvements');
const _confirm = ValueKey('worker-improvement-confirm');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final frames = SpriteFrames.createScope();
  setUpAll(
    () => frames.preload([
      MapSpriteCatalog.improvementFrame(_farm),
      MapSpriteCatalog.improvementFrame(_mine),
    ]),
  );
  tearDownAll(frames.dispose);

  testWidgets(
    'compares projected gains without auto-selecting a recommendation',
    (tester) async {
      final commands = <WorkerActionView>[];
      await tester.pumpWidget(_app(onAction: commands.add));
      await tester.pumpAndSettle();
      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Food +2'), findsOneWidget);
      expect(find.text('Gold -1'), findsOneWidget);
      expect(find.text('Defense +1'), findsOneWidget);
      expect(find.textContaining('Production '), findsNothing);
      expect(find.text('1 turn'), findsOneWidget);
      expect(find.text('3 turns'), findsOneWidget);
      expect(find.text('No change to yields'), findsOneWidget);
      expect(find.byKey(_confirm), findsNothing);
      expect(
        tester
            .widgetList<AonwSpriteThumbnail>(find.byType(AonwSpriteThumbnail))
            .map((item) => item.frame),
        [
          MapSpriteCatalog.improvementFrame(_farm),
          MapSpriteCatalog.improvementFrame(_mine),
        ],
      );
      await tester.tap(
        find.byKey(const ValueKey(('worker-improvement', _farm))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Selected'), findsOneWidget);
      expect(
        find.byTooltip(
          'Confirm improvement · Farm · 1 turn · Food +2 · Gold -1 · Defense +1',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey(('worker-improvement', _mine))),
      );
      await tester.pumpAndSettle();
      expect(commands, isEmpty);
      expect(
        find.byTooltip(
          'Confirm improvement · Mine · 3 turns · No change to yields',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_confirm));
      final sent = commands.single as ConfirmWorkerImprovementActionView;
      expect(sent.improvement, _mine);
      expect(sent.unitId, 'worker-1');
    },
  );

  testWidgets(
    'a blocked-only hex explains requirements without creating orders',
    (tester) async {
      await tester.pumpWidget(_app(blockedOnly: true));
      await tester.pumpAndSettle();
      expect(find.byKey(_blocked), findsOneWidget);
      expect(find.text('Research required'), findsOneWidget);
      expect(find.text('River required'), findsOneWidget);
      expect(find.text('A road already exists here.'), findsOneWidget);
      expect(find.byKey(_confirm), findsNothing);
      expect(
        find.byKey(const ValueKey(('worker-improvement', _farm))),
        findsNothing,
      );
      final tile = find.byKey(const ValueKey(('worker-blocked', _farm)));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byKey(_confirm), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('inspection fits $language on a narrow phone at 200%', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(readOnly: true, language: language, scale: 2, width: 280),
      );
      await tester.pumpAndSettle();
      final l10n = tester.element(find.byType(WorkerPanel)).aonwL10n;
      final choice = find.text(l10n.presentationName(_farm.name));
      await tester.ensureVisible(choice);
      await tester.pumpAndSettle();
      await tester.tap(choice);
      await tester.pumpAndSettle();
      expect(
        tester.widget<OutlinedButton>(find.byKey(_confirm)).onPressed,
        isNull,
      );
      final reason = find.text(l10n.workerImprovementBlock('requiresResearch'));
      expect(reason, findsNothing);
      final disclosure = find.byKey(_blocked);
      await tester.ensureVisible(disclosure);
      await tester.pumpAndSettle();
      await tester.tap(disclosure);
      await tester.pumpAndSettle();
      expect(reason, findsOneWidget);
      await tester.ensureVisible(reason);
      await tester.pumpAndSettle();
      expect(reason.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _app({
  String language = 'en',
  double scale = 1,
  double width = 460,
  bool readOnly = false,
  bool blockedOnly = false,
  ValueChanged<WorkerActionView>? onAction,
}) {
  final unit = testVisibleUnit(id: 'worker-1', kind: VisibleUnitKind.worker);
  var state = WorkerState(
    unitId: unit.id,
    actionsOpen: true,
    options: _options(unit, blockedOnly),
  );
  return LocalizedTestApp(
    locale: Locale(language),
    theme: AonwTheme.dark,
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: SizedBox(
          width: width,
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, update) => WorkerPanel(
                state: state,
                unit: unit,
                showCommands: false,
                readOnly: readOnly,
                onOpenChanged: (_) {},
                onPreview: (kind) => update(
                  () => state = state.copyWith(previewedImprovement: kind),
                ),
                onAction:
                    onAction ?? (_) => fail('Unexpected construction order'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

WorkerOptionsView _options(VisibleUnitView unit, bool blockedOnly) =>
    WorkerOptionsView(
      stamp: testSessionStamp(),
      unitId: unit.id,
      coordinate: unit.coordinate,
      improvements: blockedOnly
          ? const []
          : const [
              WorkerImprovementOptionView(
                improvement: _farm,
                buildTurns: 1,
                recommended: true,
                yieldDelta: YieldValueView(
                  food: 2,
                  production: 0,
                  gold: -1,
                  defense: 1,
                ),
              ),
              WorkerImprovementOptionView(
                improvement: _mine,
                buildTurns: 3,
                yieldDelta: YieldValueView(
                  food: 0,
                  production: 0,
                  gold: 0,
                  defense: 0,
                ),
              ),
            ],
      blockedImprovements: [
        for (final kind in FieldImprovementKind.values)
          if (blockedOnly || (kind != _farm && kind != _mine))
            WorkerBlockedImprovementView(
              improvement: kind,
              reason: kind == FieldImprovementKind.riverFarm
                  ? WorkerImprovementBlockView.requiresRiver
                  : WorkerImprovementBlockView.requiresResearch,
            ),
      ],
      canAssign: false,
      canBuildRoad: false,
      roadRejectionCode: WorkerRejectionCodeView.roadConstructionExistingRoad,
      automation: null,
    );
