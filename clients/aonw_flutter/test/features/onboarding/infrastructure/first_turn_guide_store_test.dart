import 'dart:convert';

import 'package:aonw_flutter/features/onboarding/application/first_turn_guide_progress.dart';
import 'package:aonw_flutter/features/onboarding/infrastructure/shared_preferences_first_turn_guide_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'persists independent recipients and sessions across store recreation',
    () async {
      final preferences = _Preferences();
      final store = SharedPreferencesFirstTurnGuideStore(
        preferences: preferences,
      );
      await Future.wait([
        store.save('local:save-1', const {
          'first': FirstTurnGuideProgress(
            step: FirstTurnGuideStep.city,
            status: FirstTurnGuideStatus.minimized,
          ),
          'second': FirstTurnGuideProgress(
            status: FirstTurnGuideStatus.disabled,
          ),
        }),
        store.save('online:match-1', const {
          'first': FirstTurnGuideProgress(step: FirstTurnGuideStep.endTurn),
        }),
      ]);
      final restored = SharedPreferencesFirstTurnGuideStore(
        preferences: preferences,
      );
      final local = await restored.load('local:save-1');
      expect(local['first']!.step, FirstTurnGuideStep.city);
      expect(local['first']!.status, FirstTurnGuideStatus.minimized);
      expect(local['second']!.status, FirstTurnGuideStatus.disabled);
      expect(
        (await restored.load('online:match-1'))['first']!.step,
        FirstTurnGuideStep.endTurn,
      );
      expect(await restored.load('missing'), isEmpty);
      expect(() => local.clear(), throwsUnsupportedError);
      expect(preferences.values['unrelated'], 'keep');
    },
  );

  test(
    'bounds session history and preserves a recently updated session',
    () async {
      final preferences = _Preferences();
      final store = SharedPreferencesFirstTurnGuideStore(
        preferences: preferences,
      );
      for (
        var i = 0;
        i < SharedPreferencesFirstTurnGuideStore.maximumSessions;
        i++
      ) {
        await store.save('local:$i', const {'first': FirstTurnGuideProgress()});
      }
      await store.save('local:0', const {
        'first': FirstTurnGuideProgress(step: FirstTurnGuideStep.city),
      });
      await store.save('local:new', const {'first': FirstTurnGuideProgress()});
      expect(await store.load('local:1'), isEmpty);
      expect(
        (await store.load('local:0'))['first']!.step,
        FirstTurnGuideStep.city,
      );
      final value =
          jsonDecode(
                preferences.values[SharedPreferencesFirstTurnGuideStore
                    .storageKey]!,
              )
              as Map<String, Object?>;
      expect(
        (value['sessions']! as Map<String, Object?>).length,
        SharedPreferencesFirstTurnGuideStore.maximumSessions,
      );
    },
  );

  test(
    'corrupt or unsupported archives cannot become tutorial instructions',
    () async {
      final preferences = _Preferences();
      final store = SharedPreferencesFirstTurnGuideStore(
        preferences: preferences,
      );
      for (final value in <Object?>[
        null,
        [],
        {'version': 2, 'sessions': <String, Object?>{}},
        {'version': 1},
        {'version': 1, 'sessions': <String, Object?>{}, 'unknown': true},
        {
          'version': 1,
          'sessions': {'': <String, Object?>{}},
        },
        {
          'version': 1,
          'sessions': {
            'local:test': {
              'first': {'step': 'unknown', 'status': 'active'},
            },
          },
        },
        {
          'version': 1,
          'sessions': {
            'local:test': {
              'first': {'step': 'city', 'status': 'unknown'},
            },
          },
        },
        {
          'version': 1,
          'sessions': {
            'local:test': {
              'first': {'step': 'city', 'status': 'active', 'unknown': true},
            },
          },
        },
      ]) {
        preferences.values[SharedPreferencesFirstTurnGuideStore.storageKey] =
            jsonEncode(value);
        await expectLater(store.load('local:test'), throwsFormatException);
      }
    },
  );

  test(
    'write failure propagates without poisoning the next serialized update',
    () async {
      final preferences = _Preferences()..faults.add('write');
      final store = SharedPreferencesFirstTurnGuideStore(
        preferences: preferences,
      );
      await expectLater(
        store.save('local:test', const {'first': FirstTurnGuideProgress()}),
        throwsStateError,
      );
      preferences.faults.clear();
      await store.save('local:test', const {
        'first': FirstTurnGuideProgress(step: FirstTurnGuideStep.research),
      });
      expect(
        (await store.load('local:test'))['first']!.step,
        FirstTurnGuideStep.research,
      );
    },
  );
}

final class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{'unrelated': 'keep'};
  final faults = <String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    if (faults.contains('write')) throw StateError('write');
    values[key] = value;
  }
}
