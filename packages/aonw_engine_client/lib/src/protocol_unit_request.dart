part of 'protocol.dart';

Map<String, Object?> _unitQuery(
  String type,
  int expectedRevision,
  String unitId,
) => {
  'type': 'query',
  'query': {
    'type': type,
    'expectedRevision': expectedRevision,
    'unitId': unitId,
  },
};

Map<String, Object?> _unitCommand(
  String type,
  int expectedRevision,
  String unitId,
) => {
  'type': 'dispatch',
  'command': {
    'type': type,
    'expectedRevision': expectedRevision,
    'unitId': unitId,
  },
};

Map<String, Object?> _merchantCommand(
  String type,
  int expectedRevision,
  String unitId,
  String destinationCityId,
) => {
  'type': 'dispatch',
  'command': {
    'type': type,
    'expectedRevision': expectedRevision,
    'unitId': unitId,
    'destinationCityId': destinationCityId,
  },
};
