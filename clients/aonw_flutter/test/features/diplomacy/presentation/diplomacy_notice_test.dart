import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_hud_hints.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_notice_host.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_event_view.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import 'diplomacy_fixture.dart';

part 'diplomacy_event_popup_tests.dart';
part 'diplomacy_notice_decision_tests.dart';
part 'diplomacy_notice_interaction_tests.dart';

void main() {
  diplomacyEventPopupTests();
  diplomacyNoticeInteractionTests();
  diplomacyNoticeDecisionTests();
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  testWidgets(
    'minimize, restore and Escape acknowledge presentation without commands',
    (tester) async {
      final actions = <DiplomacyActionView>[];
      final session = Object();
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(session: session, onAction: actions.add));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Background action'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('minimize-diplomacy-notice')));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Background action'), findsOne);
      await tester.tap(find.byKey(const ValueKey('restore-diplomacy-notice')));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Background action'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey(('accept-proposal', 'proposal-1'))),
        findsNothing,
      );
      expect(
        find.text('Our civilizations should avoid further escalation.'),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dismiss-diplomacy-notice')),
        findsNothing,
      );
      await tester.pumpWidget(_app(session: session, onAction: actions.add));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('dismiss-diplomacy-notice')),
        findsNothing,
      );
      expect(actions, isEmpty);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );
  testWidgets('popup owns gamepad input until every notice is acknowledged', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    var returnedToMap = 0;
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () => returnedToMap++,
    );
    await tester.pumpWidget(
      MapGamepadNavigationScope(
        navigation: navigation,
        child: _app(session: Object(), onAction: actions.add),
      ),
    );
    await tester.pumpAndSettle();
    expect(navigation.hasOpenPanel, isTrue);
    expect(
      navigation.handleFrame(const MapGamepadFrame(primaryActionPressed: true)),
      isTrue,
    );
    expect(actions, isEmpty);
    expect(
      navigation.handleFrame(const MapGamepadFrame(cancelPressed: true)),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(navigation.hasOpenPanel, isTrue);
    expect(
      find.text('Our civilizations should avoid further escalation.'),
      findsOneWidget,
    );
    expect(
      navigation.handleFrame(const MapGamepadFrame(cancelPressed: true)),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(navigation.hasOpenPanel, isFalse);
    expect(navigation.capturesInput, isFalse);
    expect(returnedToMap, 1);
    expect(actions, isEmpty);
    await tester.pumpWidget(const SizedBox());
    navigation.dispose();
  });

  testWidgets('pending and rejected commands keep the request available', (
    tester,
  ) async {
    final actions = <DiplomacyActionView>[];
    final session = Object();
    await tester.pumpWidget(_app(session: session, onAction: actions.add));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey(('accept-proposal', 'proposal-1'))),
    );
    expect(
      (actions.single as RespondDiplomaticProposalActionView).proposalId,
      'proposal-1',
    );
    await tester.pumpWidget(
      _app(
        session: session,
        onAction: actions.add,
        state: const DiplomacyState(
          inFlightAction: RespondDiplomaticProposalActionView(
            proposalId: 'proposal-1',
            accepted: true,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('dismiss-diplomacy-notice')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextButton>(
            find.byKey(const ValueKey('dismiss-diplomacy-notice')),
          )
          .onPressed,
      isNull,
    );
    await tester.pumpWidget(
      _app(
        session: session,
        onAction: actions.add,
        state: const DiplomacyState(
          failure: DiplomacyFailureView(DiplomacyFailureCode.requestFailed),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('diplomacy-notice-error')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey(('accept-proposal', 'proposal-1'))),
          )
          .onPressed,
      isNotNull,
    );
  });
  testWidgets(
    'blocked handoff, another recipient and read-only never reveal a request',
    (tester) async {
      final session = Object();
      for (final settings in [
        (true, true, 'player-1'),
        (false, false, 'player-1'),
        (false, true, 'player-2'),
      ]) {
        await tester.pumpWidget(
          _app(
            session: session,
            blocked: settings.$1,
            enabled: settings.$2,
            actor: settings.$3,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('dismiss-diplomacy-notice')),
          findsNothing,
        );
        expect(find.textContaining('Aleksandra'), findsNothing);
      }
    },
  );
  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    testWidgets('requests fit $language phone at 200%', (tester) async {
      _size(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(session: Object(), locale: language, scale: 2),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('dismiss-diplomacy-notice')),
        120,
      );
      expect(tester.takeException(), isNull);
    });
  }
  for (final sample in [
    ('phone', const Size(390, 844), 'pl'),
    ('tablet', const Size(1024, 768), 'de'),
    ('desktop', const Size(1440, 900), 'en'),
  ]) {
    testWidgets('request golden ${sample.$1}', (tester) async {
      _size(tester, sample.$2);
      await tester.pumpWidget(_app(session: Object(), locale: sample.$3));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(const ValueKey('notice-golden')),
        matchesGoldenFile('goldens/diplomacy_notice_${sample.$1}.png'),
      );
    });
  }
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app({
  required Object session,
  ValueChanged<DiplomacyActionView>? onAction,
  DiplomacyState state = const DiplomacyState(),
  bool blocked = false,
  bool enabled = true,
  String actor = 'player-1',
  int turn = 7,
  String locale = 'en',
  double scale = 1,
  bool reducedMotion = false,
  List<DiplomacyEventView> events = const [],
  DiplomacyView? diplomacy,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  locale: Locale(locale),
  home: RepaintBoundary(
    key: const ValueKey('notice-golden'),
    child: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reducedMotion,
        ),
        child: DiplomacyNoticeHost(
          session: session,
          state: state,
          blocked: blocked,
          enabled: enabled,
          player: _player(
            actor,
            turn: turn,
            events: events,
            diplomacy: diplomacy,
          ),
          onAction: onAction ?? (_) {},
          child: SizedBox.expand(
            child: Center(
              child: TextButton(
                onPressed: () {},
                child: const Text('Background action'),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

PlayerMapView _player(
  String actor, {
  required int turn,
  List<DiplomacyEventView> events = const [],
  DiplomacyView? diplomacy,
}) {
  final preview = PlayerMapView.preview(
    actorPlayerId: actor,
    stamp: testSessionStamp(),
    turn: turn,
    pendingAction: null,
    units: [],
    diplomacy: testDiplomacyView(status: DiplomaticRelationStatusView.hostile),
  );
  return PlayerMapView(
    actorPlayerId: actor,
    stamp: preview.stamp,
    turnMode: preview.turnMode,
    participants: const [
      MatchParticipantView(
        id: 'player-1',
        name: 'Ernest',
        colorValue: 0xff00aa33,
        country: MatchParticipantCountryView.poland,
        kind: MatchParticipantKindView.human,
      ),
      MatchParticipantView(
        id: 'player-2',
        name: 'Aleksandra',
        colorValue: 0xff3366aa,
        country: MatchParticipantCountryView.germany,
        kind: MatchParticipantKindView.human,
      ),
    ],
    fog: preview.fog,
    economy: preview.economy,
    research: preview.research,
    victory: preview.victory,
    turnView: preview.turnView,
    diplomacy: diplomacy ?? preview.diplomacy,
    recentDiplomacyEvents: events,
    units: preview.units,
  );
}
