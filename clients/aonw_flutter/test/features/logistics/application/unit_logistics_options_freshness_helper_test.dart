import 'package:aonw_flutter/features/logistics/application/unit_logistics_options_freshness.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'unit_logistics_workflow_fixture.dart';

void main() {
  test(
    'current native options require a controlled selected unit identity',
    () {
      final fixture = LogisticsWorkflowFixture()..readyOptions();
      expect(
        unitLogisticsOptionsAreCurrent(
          fixture.logistics,
          fixture.state.recipient,
          'unit-a',
        ),
        isTrue,
      );
      expect(
        unitLogisticsOptionsAreCurrent(
          fixture.logistics,
          fixture.state.recipient,
          'unit-b',
        ),
        isFalse,
      );
    },
  );
  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('army detachment options fail closed after $field changes', () {
      final fixture = LogisticsWorkflowFixture()..readyOptions();
      fixture.recipient(stamp: changedLogisticsStamp(field));
      expect(
        unitLogisticsOptionsAreCurrent(
          fixture.logistics,
          fixture.state.recipient,
          'unit-a',
        ),
        isFalse,
      );
    });
  }
  for (final gate in ['loading', 'pending', 'failure', 'missing']) {
    test('$gate never exposes detachment callbacks', () {
      final fixture = LogisticsWorkflowFixture()..readyOptions();
      final state = switch (gate) {
        'loading' => fixture.logistics.copyWith(loading: true),
        'pending' => fixture.logistics.copyWith(
          inFlightAction: const AutoExploreActionView(unitId: 'unit-a'),
        ),
        'failure' => fixture.logistics.copyWith(
          failure: const UnitLogisticsFailureView(
            UnitLogisticsFailureCode.requestFailed,
          ),
        ),
        _ => null,
      };
      expect(
        unitLogisticsOptionsAreCurrent(
          state,
          fixture.state.recipient,
          'unit-a',
        ),
        isFalse,
      );
    });
  }
}
