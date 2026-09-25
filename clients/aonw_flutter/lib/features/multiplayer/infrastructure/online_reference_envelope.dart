import 'dart:convert';

/// Binds the portable locator to the configured server. Never follows file URLs.
abstract final class OnlineReferenceEnvelope {
  static String wrap({required String origin, required String document}) {
    if (utf8.encode(document).length > 4096) {
      throw const FormatException('Reference too large.');
    }
    return jsonEncode({
      'format': 'aonw.online-reference.bundle',
      'version': 1,
      'origin': origin,
      'reference': document,
    });
  }

  static String unwrap({required String origin, required String document}) {
    if (utf8.encode(document).length > 8192) {
      throw const FormatException('Reference too large.');
    }
    final value = jsonDecode(document);
    if (value is! Map<String, Object?> ||
        value.length != 4 ||
        value['format'] != 'aonw.online-reference.bundle' ||
        value['version'] != 1 ||
        value['origin'] != origin ||
        value['reference'] is! String) {
      throw const FormatException('Incompatible online reference.');
    }
    final reference = value['reference']! as String;
    if (utf8.encode(reference).length > 4096) {
      throw const FormatException('Reference too large.');
    }
    return reference;
  }
}
