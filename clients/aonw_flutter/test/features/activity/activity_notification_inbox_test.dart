import 'package:aonw_flutter/features/activity/application/activity_notification_inbox.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'activity_notification_fixture.dart';

void main() {
  test('keeps two noteworthy events and leaves routine noise in history', () {
    final inbox = ActivityNotificationInbox()..synchronize('session', 10);
    final player = notificationPlayer(11);
    inbox.observe(
      notificationHistory(player, [
        notificationEntry(9, kind: TurnActivityKindView.turnEnded),
        notificationEntry(8, kind: TurnActivityKindView.technologyResearched),
        notificationEntry(7, kind: TurnActivityKindView.diplomaticMessageSent),
        notificationEntry(6, kind: TurnActivityKindView.unitMoved),
        notificationEntry(5),
        notificationEntry(4),
        notificationEntry(3, kind: TurnActivityKindView.cityDestroyed),
        notificationEntry(2),
      ]),
      player,
    );
    expect(inbox.items.map((item) => item.entry.sequence), [3, 5]);
    expect(inbox.items.first.priority, ActivityNotificationPriority.important);
  });

  test('initial history and dismissed reconnect duplicates never reappear', () {
    final inbox = ActivityNotificationInbox()..synchronize('session', 10);
    final player = notificationPlayer(11);
    final history = notificationHistory(player, [
      notificationEntry(2),
      notificationEntry(1, revision: 10),
    ]);
    inbox.observe(history, player);
    expect(inbox.items.length, 1);
    inbox.dismiss(2);
    inbox.observe(history, player);
    expect(inbox.items, isEmpty);
  });

  test(
    'rejects foreign recipient or stamp and clears on session replacement',
    () {
      final inbox = ActivityNotificationInbox()..synchronize('session', 10);
      final player = notificationPlayer(11);
      inbox.observe(
        notificationHistory(notificationPlayer(11, actor: 'other'), [
          notificationEntry(1),
        ]),
        player,
      );
      inbox.observe(
        notificationHistory(notificationPlayer(12), [notificationEntry(1)]),
        player,
      );
      expect(inbox.items, isEmpty);
      inbox.observe(
        notificationHistory(player, [notificationEntry(1)]),
        player,
      );
      expect(inbox.items.length, 1);
      inbox.synchronize('replacement', 11);
      expect(inbox.items, isEmpty);
      inbox.observe(
        notificationHistory(player, [notificationEntry(1)]),
        player,
      );
      expect(inbox.items, isEmpty);
    },
  );
}
