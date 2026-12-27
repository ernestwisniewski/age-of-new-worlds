import 'package:aonw_flutter/features/activity/application/activity_notification_inbox.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_activity_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'activity_notification_fixture.dart';

void main() {
  test('important cards precede the group and ignore routine noise', () {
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
    expect(inbox.items.last.counts, {
      TurnActivityKindView.cityBuiltBuilding: 3,
    });
  });

  test('partial overlapping pages count only newly observed sequences', () {
    final inbox = ActivityNotificationInbox()..synchronize('session', 10);
    final player = notificationPlayer(11);
    final page = notificationHistory(
      player,
      [
        notificationEntry(91),
        notificationEntry(91),
        notificationEntry(89, kind: TurnActivityKindView.cityFounded),
        notificationEntry(88, revision: 10),
      ],
      truncated: true,
      nextBeforeSequence: 88,
    );
    inbox.observe(page, player);
    inbox.observe(page, player);
    expect(inbox.items.single.count, 2);

    final next = notificationPlayer(12);
    final update = notificationHistory(
      next,
      [
        notificationEntry(
          99,
          revision: 12,
          kind: TurnActivityKindView.cityFounded,
        ),
        notificationEntry(91),
      ],
      truncated: true,
      nextBeforeSequence: 91,
    );
    inbox.observe(update, next);
    expect(inbox.items.single.counts.entries.map((e) => (e.key, e.value)), [
      (TurnActivityKindView.cityFounded, 2),
      (TurnActivityKindView.cityBuiltBuilding, 1),
    ]);
    inbox.dismiss(inbox.items.single.entry.sequence);
    inbox.observe(update, next);
    expect(inbox.items, isEmpty);
    inbox.observe(
      notificationHistory(next, [notificationEntry(100, revision: 12)]),
      next,
    );
    expect(inbox.items.single.grouped, isFalse);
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
