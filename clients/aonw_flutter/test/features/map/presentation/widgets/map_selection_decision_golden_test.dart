import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_overlay.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_hud.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import 'map_construction_decision_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  for (final sample in [
    (
      name: 'worker_phone_pl_200',
      size: const Size(390, 844),
      locale: const Locale('pl'),
      scale: 2.0,
      founding: false,
    ),
    (
      name: 'founding_phone_pl_200',
      size: const Size(390, 844),
      locale: const Locale('pl'),
      scale: 2.0,
      founding: true,
    ),
    (
      name: 'founding_desktop',
      size: const Size(1440, 900),
      locale: const Locale('en'),
      scale: 1.0,
      founding: true,
    ),
  ]) {
    testWidgets('fixed decision dock ${sample.name}', (tester) async {
      final fixture = ConstructionDecisionFixture(founding: sample.founding);
      addTearDown(fixture.controller.dispose);
      tester.view.physicalSize = sample.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await fixture.controller.load();
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: sample.locale,
          theme: AonwTheme.dark,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(sample.scale),
                disableAnimations: true,
              ),
              child: RepaintBoundary(
                key: const ValueKey('decision-dock-golden'),
                child: Scaffold(body: _Dock(fixture: fixture)),
              ),
            ),
          ),
        ),
      );
      await fixture.open(tester);
      // This isolated dock has no animated Flame founding border.
      await tester.pumpAndSettle();
      expect(
        find.byKey(ValueKey(fixture.confirmKey)).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey(fixture.cancelKey)).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('decision-dock-golden')),
        matchesGoldenFile('goldens/decision_dock_${sample.name}.png'),
      );
    });
  }
}

final class _Dock extends StatelessWidget {
  const _Dock({required this.fixture});
  final ConstructionDecisionFixture fixture;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: fixture.controller,
    builder: (context, _) {
      final ready = fixture.controller.state as GameSessionReady;
      return TurnPresentationOverlays(
        turn: ready.recipient.turnView,
        turnMode: ready.recipient.turnMode,
        action: ready.turnAction,
        localAiTurn: ready.localAiTurn,
        onPrimaryAction: () async {},
        selection: MapSelectionOverlay(
          scene: ready.scene,
          interaction: ready.interaction,
          controller: fixture.controller,
        ),
      );
    },
  );
}
