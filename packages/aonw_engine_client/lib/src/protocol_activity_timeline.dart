import 'package:aonw_engine_client/src/protocol_json.dart';

final class AonwActivityTimelinePoint {
  const AonwActivityTimelinePoint({
    required this.turn,
    required this.combat,
    required this.city,
    required this.diplomacy,
    required this.technology,
    required this.other,
  });

  factory AonwActivityTimelinePoint.fromJson(Object? source) {
    final value = readObject(source, 'activity timeline point');
    requireKeys(value, const {
      'turn',
      'combat',
      'city',
      'diplomacy',
      'technology',
      'other',
    }, 'activity timeline point');
    final point = AonwActivityTimelinePoint(
      turn: readUnsigned(value['turn'], 'activity timeline turn'),
      combat: readUnsigned(value['combat'], 'activity combat count'),
      city: readUnsigned(value['city'], 'activity city count'),
      diplomacy: readUnsigned(value['diplomacy'], 'activity diplomacy count'),
      technology: readUnsigned(
        value['technology'],
        'activity technology count',
      ),
      other: readUnsigned(value['other'], 'activity other count'),
    );
    final count =
        point.combat +
        point.city +
        point.diplomacy +
        point.technology +
        point.other;
    if (count == 0 || count > 2048) {
      throw const FormatException(
        'Activity timeline counts exceed retained bounds.',
      );
    }
    return point;
  }

  final int turn;
  final int combat;
  final int city;
  final int diplomacy;
  final int technology;
  final int other;
}
