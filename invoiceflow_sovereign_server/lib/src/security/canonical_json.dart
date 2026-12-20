import 'dart:convert';

/// Deterministic canonical JSON: object keys sorted lexicographically,
/// no insignificant whitespace, UTF-8 safe via jsonEncode for primitives.
String canonicalJson(Object? value) => _encode(value);

String _encode(Object? v) {
  if (v == null) return 'null';
  if (v is String) return jsonEncode(v);
  if (v is bool) return jsonEncode(v);
  if (v is num) {
    // Cross-platform (VM + Flutter web/JS) normalization: whole numbers encode
    // identically whether they arrive as int or double (e.g. 1 == 1.0 -> "1").
    if (v is int) return v.toString();
    if (v.isFinite && v == v.truncateToDouble()) {
      return v.toInt().toString();
    }
    return v.toString();
  }
  if (v is List) return '[${v.map(_encode).join(',')}]';
  if (v is Map) {
    final entries = <String, Object?>{};
    for (final e in v.entries) {
      entries[e.key.toString()] = e.value;
    }
    final keys = entries.keys.toList()..sort();
    return '{${keys.map((k) => '${jsonEncode(k)}:${_encode(entries[k])}').join(',')}}';
  }
  return jsonEncode(v.toString());
}

Map<String, dynamic> canonicalRoundTrip(Map<String, dynamic> m) =>
    jsonDecode(canonicalJson(m)) as Map<String, dynamic>;
