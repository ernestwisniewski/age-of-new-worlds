import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';

Map<String, dynamic> cityEconomyProtocolFixture({
  required AonwSessionStamp stamp,
  String cityId = 'preview-city',
}) {
  final document =
      jsonDecode(
            File(
              '../../tests/fixtures/client_protocol/city_economy_details_response.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final result =
      ((document['outcome'] as Map)['response'] as Map)['result']
          as Map<String, dynamic>;
  result['stamp'] = {
    'revision': stamp.revision,
    'stateDigest': stamp.stateDigest,
    'mapHash': stamp.mapHash,
    'rulesetHash': stamp.rulesetHash,
  };
  result['cityId'] = cityId;
  ((result['details'] as Map)['cohesion'] as Map)['coreCityId'] = cityId;
  return result;
}
