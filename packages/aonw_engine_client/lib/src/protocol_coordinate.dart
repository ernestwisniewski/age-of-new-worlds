import 'package:aonw_engine_client/src/protocol_json.dart';

final class AonwCoordinate {
  const AonwCoordinate({required this.col, required this.row});

  factory AonwCoordinate.fromJson(Object? source) {
    final value = readObject(source, 'coordinate');
    requireKeys(value, const {'col', 'row'}, 'coordinate');
    return AonwCoordinate(
      col: readInt(value['col'], 'coordinate column'),
      row: readInt(value['row'], 'coordinate row'),
    );
  }

  final int col;
  final int row;

  /// Whether this can denote a tile. The recipient checks actual map bounds.
  bool get isMapPosition => _isMapIndex(col) && _isMapIndex(row);

  static bool _isMapIndex(int value) => value >= 0 && value <= 0x7fffffff;
}
