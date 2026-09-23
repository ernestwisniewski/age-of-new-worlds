import 'dart:async';

import 'package:aonw_flutter/features/map/application/client_session_identity.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_workflow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'retains each hotseat recipient and persists manual and automatic archives',
    () async {
      final store = _Store();
      final workflow = _workflow(store);
      final fresh = ClientSessionIdentity();
      await workflow.observe(fresh);
      workflow.update(
        'first',
        const FirstTurnGuideProgress(step: FirstTurnGuideStep.city),
      );
      workflow.update(
        'second',
        const FirstTurnGuideProgress(status: FirstTurnGuideStatus.disabled),
      );
      expect(store.writes, isEmpty);
      final saved = fresh.withSave('manual').withSave('automatic');
      await workflow.observe(saved);
      await workflow.flush();
      expect(store.writes, ['local:manual', 'local:automatic']);
      expect(workflow.progress('first').step, FirstTurnGuideStep.city);
      expect(workflow.progress('second').status, FirstTurnGuideStatus.disabled);
      final restored = _workflow(store);
      await restored.observe(
        ClientSessionIdentity(restoreKey: 'local:automatic'),
      );
      expect(restored.progress('first').step, FirstTurnGuideStep.city);
      expect(restored.progress('second').status, FirstTurnGuideStatus.disabled);
      await restored.observe(ClientSessionIdentity());
      expect(restored.progress('first').step, FirstTurnGuideStep.selection);
    },
  );

  test(
    'late load cannot overwrite a replaced session or notify after disposal',
    () async {
      for (final dispose in [false, true]) {
        final store = _Store();
        final response = Completer<Map<String, FirstTurnGuideProgress>>();
        store.pending = response;
        var notifications = 0;
        final workflow = _workflow(store, onChanged: () => notifications++);
        final loading = workflow.observe(
          ClientSessionIdentity(restoreKey: 'old'),
        );
        await Future<void>.delayed(Duration.zero);
        expect(workflow.loaded, isFalse);
        if (dispose) {
          workflow.dispose();
        } else {
          await workflow.observe(ClientSessionIdentity());
        }
        final before = notifications;
        response.complete({
          'first': const FirstTurnGuideProgress(
            step: FirstTurnGuideStep.endTurn,
          ),
        });
        await loading;
        expect(notifications, before);
        expect(workflow.progress('first').step, FirstTurnGuideStep.selection);
      }
    },
  );

  test(
    'a save created during preference loading receives the restored progress',
    () async {
      final store = _Store();
      final response = Completer<Map<String, FirstTurnGuideProgress>>();
      store.pending = response;
      final workflow = _workflow(store);
      final identity = ClientSessionIdentity(restoreKey: 'local:old');
      final loading = workflow.observe(identity);
      await Future<void>.delayed(Duration.zero);
      await workflow.observe(identity.withSave('new'));
      response.complete({
        'first': const FirstTurnGuideProgress(
          step: FirstTurnGuideStep.research,
        ),
      });
      await loading;
      await workflow.flush();
      expect(
        store.values['local:new']!['first']!.step,
        FirstTurnGuideStep.research,
      );
    },
  );

  test('failures leave the guide usable and queued writes recover', () async {
    final store = _Store()..fail = true;
    final errors = <Object>[];
    final workflow = _workflow(
      store,
      onFailure: (error, _) => errors.add(error),
    );
    await workflow.observe(ClientSessionIdentity(restoreKey: 'online:match'));
    expect(workflow.loaded, isTrue);
    workflow.update(
      'first',
      const FirstTurnGuideProgress(step: FirstTurnGuideStep.orders),
    );
    await workflow.flush();
    expect(errors, hasLength(2));
    store.fail = false;
    workflow.update('first', workflow.progress('first').next());
    await workflow.flush();
    expect(
      store.values['online:match']!['first']!.step,
      FirstTurnGuideStep.research,
    );
  });

  test(
    'minimize restores its step and skipped or disabled guides restart explicitly',
    () {
      const progress = FirstTurnGuideProgress(step: FirstTurnGuideStep.city);
      expect(
        progress.withStatus(FirstTurnGuideStatus.minimized).restore().step,
        FirstTurnGuideStep.city,
      );
      expect(
        progress.withStatus(FirstTurnGuideStatus.disabled).restore().step,
        FirstTurnGuideStep.selection,
      );
      expect(
        progress.withStatus(FirstTurnGuideStatus.completed).restore().status,
        FirstTurnGuideStatus.active,
      );
      expect(
        const FirstTurnGuideProgress(
          step: FirstTurnGuideStep.endTurn,
        ).next().status,
        FirstTurnGuideStatus.completed,
      );
      expect(
        const FirstTurnGuideProgress().previous().step,
        FirstTurnGuideStep.selection,
      );
    },
  );
}

FirstTurnGuideWorkflow _workflow(
  _Store store, {
  void Function()? onChanged,
  FirstTurnGuideDiagnostic? onFailure,
}) => FirstTurnGuideWorkflow(
  store: store,
  onChanged: onChanged ?? () {},
  onFailure: onFailure ?? (_, _) {},
);

final class _Store implements FirstTurnGuideStore {
  final values = <String, Map<String, FirstTurnGuideProgress>>{};
  final writes = <String>[];
  Completer<Map<String, FirstTurnGuideProgress>>? pending;
  bool fail = false;
  @override
  Future<Map<String, FirstTurnGuideProgress>> load(String key) async {
    if (fail) throw StateError('load');
    return pending?.future ?? values[key] ?? {};
  }

  @override
  Future<void> save(
    String key,
    Map<String, FirstTurnGuideProgress> value,
  ) async {
    if (fail) throw StateError('save');
    writes.add(key);
    values[key] = value;
  }
}
