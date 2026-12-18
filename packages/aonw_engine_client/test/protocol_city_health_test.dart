import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  final response = File(
    '../../tests/fixtures/client_protocol/city_planning_response.json',
  ).readAsStringSync();
  final result =
      AonwClientResponse.parse(response).require<AonwQueryResponse>().result
          as AonwCityPlanningResult;
  final hash = result.stamp.rulesetHash;

  test('the session ruleset identifies the public city base health', () {
    expect(cityBaseHitPointsForRuleset(hash), 16);
  });

  test('unknown and malformed ruleset hashes never use a default', () {
    for (final invalid in [
      result.stamp.mapHash,
      '',
      hash.toUpperCase(),
      hash.substring(1),
      ' $hash',
      '$hash\n',
    ]) {
      expect(cityBaseHitPointsForRuleset(invalid), isNull, reason: invalid);
    }
  });
}
