import 'package:aonw_engine_client/src/protocol_coordinate.dart';
import 'package:aonw_engine_client/src/protocol_json.dart';

/// Both a repair offer and the unfinished job include the current tile.
List<AonwCoordinate> readRepairPath(Object? source, AonwCoordinate origin) {
  if (source is! List || source.isEmpty || source.length > 1200) {
    throw const FormatException('Invalid repair path length.');
  }
  final seen = <(int, int)>{};
  var previous = origin;
  return readList(source, 'repair path', (item, index) {
    final hex = AonwCoordinate.fromJson(item);
    final validStep = index == 0
        ? hex.col == origin.col && hex.row == origin.row
        : _adjacent(previous, hex);
    if (!validStep || !hex.isMapPosition || !seen.add((hex.col, hex.row))) {
      throw const FormatException('Invalid repair path.');
    }
    previous = hex;
    return hex;
  });
}

bool _adjacent(AonwCoordinate a, AonwCoordinate b) {
  final dc = (a.col - b.col).abs();
  final dr = b.row - a.row;
  if (dc == 0) return dr.abs() == 1;
  return dc == 1 && (dr == 0 || dr == (a.col.isOdd ? 1 : -1));
}
