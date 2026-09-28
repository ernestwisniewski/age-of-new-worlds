import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/activity/application/activity_notification_inbox.dart';
import 'package:aonw_flutter/features/activity/presentation/activity_notification_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import 'activity_notification_fixture.dart';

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

  for (final (locale, scale, name) in [
    ('pl', 1.0, 'notification_phone_pl'),
    ('de', 2.0, 'notification_large_text_de'),
  ]) {
    testWidgets('activity notification golden $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_screen(Locale(locale), scale));
      await tester.pumpAndSettle();
      for (final action in [
        'dismiss-activity-notification',
        'activity-notification-history',
        'activity-notification-focus',
      ]) {
        final button = find.byKey(ValueKey((action, 1)));
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('notification-golden')),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}

Widget _screen(Locale locale, double scale) => LocalizedTestApp(
  locale: locale,
  theme: AonwTheme.dark,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: RepaintBoundary(
          key: const ValueKey('notification-golden'),
          child: SizedBox.expand(
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ActivityNotificationCard(
                    notification: ActivityNotification(
                      notificationEntry(1),
                      ActivityNotificationPriority.routine,
                    ),
                    playerNames: const {},
                    onDismiss: () {},
                    onHistory: () {},
                    onFocus: () {},
                    onInteraction: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);
