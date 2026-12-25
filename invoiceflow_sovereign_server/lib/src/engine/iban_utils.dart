/// Pure-Dart ISO 13616 IBAN mod-97 check and conservative single-character
/// OCR confusion repair (identical across Dart VM and JS).
library;

const Map<String, String> _ocrCheckDigitMap = {
  'O': '0',
  'I': '1',
  'L': '1',
  'S': '5',
  'B': '8',
  'Z': '2',
};

const Map<String, List<String>> _ocrConfusions = {
  '0': ['O'],
  'O': ['0'],
  '1': ['I', 'L'],
  'I': ['1', 'L'],
  'L': ['1', 'I'],
  '5': ['S'],
  'S': ['5'],
  '8': ['B'],
  'B': ['8'],
  '2': ['Z'],
  'Z': ['2'],
};

final RegExp _ibanStrictShape = RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]{11,30}$');
final RegExp _ibanOcrShape = RegExp(r'^[A-Z]{2}[0-9OILSBZ]{2}[A-Z0-9]{11,30}$');

/// Computes ISO 13616 `mod 97 == 1` checksum without BigInt precision drift.
bool isValidIbanMod97(String raw) {
  final s = raw.replaceAll(RegExp(r'[\s\-_]+'), '').toUpperCase();
  if (s.length < 15 || s.length > 34 || !_ibanStrictShape.hasMatch(s)) {
    return false;
  }
  final rearranged = s.substring(4) + s.substring(0, 4);
  var rem = 0;
  for (var i = 0; i < rearranged.length; i++) {
    final code = rearranged.codeUnitAt(i);
    if (code >= 48 && code <= 57) {
      rem = (rem * 10 + (code - 48)) % 97;
    } else if (code >= 65 && code <= 90) {
      final val = code - 55; // A=10 .. Z=35
      rem = (rem * 100 + val) % 97;
    } else {
      return false;
    }
  }
  return rem == 1;
}

/// Normalizes guaranteed check-digit positions (indices 2..3) and applies a
/// single-character OCR confusion flip inside the BBAN iff **exactly one**
/// candidate satisfies ISO 13616 `mod 97 == 1`.
String normalizeAndRepairIbanOcr(String raw) {
  final compact = raw.replaceAll(RegExp(r'[\s\-_]+'), '').toUpperCase();
  if (compact.length < 15 ||
      compact.length > 34 ||
      !_ibanOcrShape.hasMatch(compact)) {
    return compact;
  }
  final chars = compact.split('');
  chars[2] = _ocrCheckDigitMap[chars[2]] ?? chars[2];
  chars[3] = _ocrCheckDigitMap[chars[3]] ?? chars[3];
  final normalized = chars.join();
  if (isValidIbanMod97(normalized)) return normalized;

  String? uniqueHit;
  var hitCount = 0;
  for (var i = 4; i < chars.length; i++) {
    final alts = _ocrConfusions[chars[i]];
    if (alts == null) continue;
    final orig = chars[i];
    for (final alt in alts) {
      chars[i] = alt;
      final candidate = chars.join();
      if (isValidIbanMod97(candidate)) {
        uniqueHit = candidate;
        hitCount++;
        if (hitCount > 1) {
          chars[i] = orig;
          return normalized;
        }
      }
    }
    chars[i] = orig;
  }
  return hitCount == 1 ? uniqueHit! : normalized;
}
