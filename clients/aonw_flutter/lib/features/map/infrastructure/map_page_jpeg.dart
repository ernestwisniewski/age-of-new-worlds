import 'dart:typed_data';

const _app0 = 0xffe0;
const _quantization = 0xffdb;
const _baselineFrame = 0xffc0;
const _huffman = 0xffc4;
const _scan = 0xffda;

/// Reads only the baseline JFIF layout emitted by the map compiler. The
/// caller verifies the file digest first. Unrecognized layouts (including
/// EXIF orientation and progressive scans) fall back to Flutter's codec.
(int, int)? mapPageJpegSize(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final end = data.lengthInBytes - 2;
  if (end < 2 || data.getUint16(0) != 0xffd8 || data.getUint16(end) != 0xffd9) {
    return null;
  }
  var offset = 2;
  (int, int)? size;
  for (final marker in const [
    _app0,
    _quantization,
    _baselineFrame,
    _huffman,
    _scan,
  ]) {
    final segment = _segment(data, offset, marker);
    if (segment == null || !_supported(marker, segment)) return null;
    if (marker == _baselineFrame) {
      size = (segment.getUint16(3), segment.getUint16(1));
    }
    offset += 4 + segment.lengthInBytes;
  }
  return offset < end ? size : null;
}

ByteData? _segment(ByteData data, int offset, int marker) {
  if (offset + 4 > data.lengthInBytes || data.getUint16(offset) != marker) {
    return null;
  }
  // JPEG lengths include their two length bytes, excluding the marker.
  final length = data.getUint16(offset + 2);
  final next = offset + 2 + length;
  if (length < 2 || next > data.lengthInBytes - 2) return null;
  return ByteData.sublistView(data, offset + 4, next);
}

bool _supported(int marker, ByteData payload) => switch (marker) {
  _app0 =>
    payload.lengthInBytes >= 14 &&
        payload.getUint32(0) == 0x4a464946 &&
        payload.getUint8(4) == 0,
  _quantization => payload.lengthInBytes >= 65,
  _baselineFrame => _rgbFrame(payload),
  _huffman => payload.lengthInBytes >= 18,
  _scan => payload.lengthInBytes == 10 && payload.getUint8(0) == 3,
  _ => false,
};

bool _rgbFrame(ByteData frame) =>
    frame.lengthInBytes == 15 &&
    frame.getUint8(0) == 8 &&
    frame.getUint8(5) == 3 &&
    frame.getUint16(1) > 0 &&
    frame.getUint16(3) > 0;
