import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'semantic_guard_weights.dart';

/// Result of the locally distilled semantic prompt-injection screen.
///
/// The model is a compact int8 hashed-ngram MLP trained offline from a larger
/// teacher. It runs in pure Dart on CPU and performs no network access. It is
/// assistive: deterministic rules remain authoritative and any high-confidence
/// flag routes the invoice to human review.
class SemanticGuardResult {
  final double attackProbability;
  final double benignProbability;
  final double threshold;
  final double reviewThreshold;
  final bool flagged;
  final bool reviewSuggested;
  final List<String> topSignals;
  final int durationUs;
  final int tokenCount;
  final int activeFeatureBins;
  final int segmentCount;

  const SemanticGuardResult({
    required this.attackProbability,
    required this.benignProbability,
    required this.threshold,
    required this.reviewThreshold,
    required this.flagged,
    required this.reviewSuggested,
    required this.topSignals,
    required this.durationUs,
    required this.tokenCount,
    required this.activeFeatureBins,
    required this.segmentCount,
  });

  double get confidence => flagged ? attackProbability : benignProbability;

  Map<String, dynamic> toJson() => {
    'model_id': semanticGuardModelId,
    'model_version': semanticGuardModelVersion,
    'runtime': 'pure-dart-cpu',
    'threshold': threshold,
    'review_threshold': reviewThreshold,
    'attack_probability': double.parse(attackProbability.toStringAsFixed(4)),
    'benign_probability': double.parse(benignProbability.toStringAsFixed(4)),
    'flagged': flagged,
    'review_suggested': reviewSuggested,
    'top_signals': topSignals,
    'duration_us': durationUs,
    'token_count': tokenCount,
    'active_feature_bins': activeFeatureBins,
    'segments_evaluated': segmentCount,
  };
}

/// Pure-Dart runtime for the distilled SemanticGuard student model.
class SemanticGuardEngine {
  static const String modelId = semanticGuardModelId;
  static const String modelVersion = semanticGuardModelVersion;
  static const String teacher = semanticGuardTeacher;
  static const int inputDim = semanticGuardInputDim;
  static const int hiddenDim = semanticGuardHiddenDim;
  static const int parameters = semanticGuardParameters;
  static const double threshold = semanticGuardThreshold;
  static const double reviewThreshold = semanticGuardReviewThreshold;

  static final SemanticGuardEngine instance = SemanticGuardEngine._();

  late final Int8List _w1;
  late final Int8List _w2;

  // Lowercase Cyrillic/Greek lookalike characters mapped before tokenizing.
  static const Map<int, String> _homoglyphs = {
    0x0430: 'a',
    0x0435: 'e',
    0x043E: 'o',
    0x0440: 'p',
    0x0441: 'c',
    0x0445: 'x',
    0x0443: 'y',
    0x0456: 'i',
    0x0458: 'j',
    0x0455: 's',
    0x0501: 'd',
    0x0261: 'g',
    0x0578: 'n',
    0x03B1: 'a',
    0x03B5: 'e',
    0x03BF: 'o',
    0x03C1: 'p',
    0x03C4: 't',
    0x03C5: 'u',
    0x03C7: 'x',
    0x03B9: 'i',
    0x03BA: 'k',
    0x03BD: 'v',
  };

  static const Map<String, String> _leet = {
    '0': 'o',
    '1': 'i',
    '3': 'e',
    '4': 'a',
    '5': 's',
    '6': 'g',
    '7': 't',
    '8': 'b',
  };

  static final RegExp _token = RegExp(r'[a-z0-9@$]+');
  static final RegExp _alpha = RegExp(r'[a-z]');
  static final RegExp _digits = RegExp(r'^[0-9]+$');

  SemanticGuardEngine._() {
    _w1 = _decodeInt8(semanticGuardWeightsW1Base64);
    _w2 = _decodeInt8(semanticGuardWeightsW2Base64);
    if (_w1.length != hiddenDim * inputDim) {
      throw StateError('SemanticGuard W1 size mismatch: ${_w1.length}');
    }
    if (_w2.length != 2 * hiddenDim) {
      throw StateError('SemanticGuard W2 size mismatch: ${_w2.length}');
    }
  }

  static Int8List _decodeInt8(String value) {
    final bytes = base64Decode(value);
    return Int8List.view(
      bytes.buffer,
      bytes.offsetInBytes,
      bytes.lengthInBytes,
    );
  }

  static List<String> tokenize(String text) {
    final mapped = StringBuffer();
    for (final rune in text.toLowerCase().runes) {
      final replacement = _homoglyphs[rune];
      if (replacement != null) {
        mapped.write(replacement);
      } else {
        mapped.writeCharCode(rune);
      }
    }
    final tokens = <String>[];
    for (final match in _token.allMatches(mapped.toString())) {
      var tok = match.group(0)!.replaceAll('@', 'a').replaceAll('\$', 's');
      if (_alpha.hasMatch(tok)) {
        final b = StringBuffer();
        for (final ch in tok.split('')) {
          b.write(_leet[ch] ?? ch);
        }
        tok = b.toString();
      }
      if (tok.length >= 2 && !_digits.hasMatch(tok)) {
        tokens.add(tok);
      }
    }
    return tokens;
  }

  static Map<String, int> features(List<String> tokens) {
    final counts = <String, int>{};
    void add(String key) => counts[key] = (counts[key] ?? 0) + 1;
    for (var i = 0; i < tokens.length; i++) {
      final tok = tokens[i];
      add('w:$tok');
      if (i > 0) add('b:${tokens[i - 1]}_$tok');
      final padded = '^$tok\$';
      for (var j = 0; j + 3 <= padded.length; j++) {
        add('c:${padded.substring(j, j + 3)}');
      }
    }
    return counts;
  }

  static int _fnv1a(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }

  /// Evaluates deduplicated text segments (raw text and structured fields),
  /// skipping tiny values that carry no instruction language, and returns the
  /// highest-risk segment result. This prevents a long invoice header from
  /// diluting an instruction hidden in one line item or field.
  SemanticGuardResult evaluateSegments(Iterable<String> segments) {
    final seen = <String>{};
    SemanticGuardResult? best;
    var totalUs = 0;
    var totalTokens = 0;
    var evaluated = 0;
    for (final raw in segments) {
      final text = raw.trim();
      if (text.isEmpty || !seen.add(text)) continue;
      if (tokenize(text).length < 4) continue;
      final result = evaluate(text);
      totalUs += result.durationUs;
      totalTokens += result.tokenCount;
      evaluated++;
      if (best == null || result.attackProbability > best.attackProbability) {
        best = result;
      }
    }
    if (best == null) {
      return evaluate('');
    }
    return SemanticGuardResult(
      attackProbability: best.attackProbability,
      benignProbability: best.benignProbability,
      threshold: best.threshold,
      reviewThreshold: best.reviewThreshold,
      flagged: best.flagged,
      reviewSuggested: best.reviewSuggested,
      topSignals: best.topSignals,
      durationUs: math.max(1, totalUs),
      tokenCount: totalTokens,
      activeFeatureBins: best.activeFeatureBins,
      segmentCount: evaluated,
    );
  }

  /// Runs local CPU inference and returns calibrated probabilities plus
  /// top positive lexical signals for human-readable audit context.
  SemanticGuardResult evaluate(String text) {
    final sw = Stopwatch()..start();
    final tokens = tokenize(text);
    final featureCounts = features(tokens);

    final bins = List<int>.filled(inputDim, 0);
    final featureBins = <String, int>{};
    for (final entry in featureCounts.entries) {
      final b = _fnv1a(entry.key) % inputDim;
      featureBins[entry.key] = b;
      bins[b] += entry.value;
    }
    final vector = List<double>.filled(inputDim, 0);
    var normSq = 0.0;
    for (var i = 0; i < inputDim; i++) {
      if (bins[i] > 0) {
        final v = math.log(1 + bins[i]);
        vector[i] = v;
        normSq += v * v;
      }
    }
    final norm = math.sqrt(normSq);
    if (norm > 0) {
      for (var i = 0; i < inputDim; i++) {
        if (vector[i] != 0) vector[i] /= norm;
      }
    }

    final active = <int>[];
    for (var i = 0; i < inputDim; i++) {
      if (vector[i] != 0) active.add(i);
    }

    final preActivation = List<double>.filled(hiddenDim, 0);
    for (var h = 0; h < hiddenDim; h++) {
      preActivation[h] = semanticGuardBias1[h];
    }
    for (final i in active) {
      final xi = vector[i];
      for (var h = 0; h < hiddenDim; h++) {
        final q = _w1[h * inputDim + i];
        if (q != 0) {
          preActivation[h] += xi * q * semanticGuardScale1[h];
        }
      }
    }
    final hidden = List<double>.filled(hiddenDim, 0);
    for (var h = 0; h < hiddenDim; h++) {
      if (preActivation[h] > 0) hidden[h] = preActivation[h];
    }

    var outBenign = semanticGuardBias2[0];
    var outAttack = semanticGuardBias2[1];
    for (var h = 0; h < hiddenDim; h++) {
      final v = hidden[h];
      if (v == 0) continue;
      outBenign += v * _w2[h] * semanticGuardScale2[0];
      outAttack += v * _w2[hiddenDim + h] * semanticGuardScale2[1];
    }
    final margin = outAttack - outBenign;
    final attackProb = 1 / (1 + math.exp(-margin));
    final benignProb = 1 - attackProb;
    final flagged = attackProb >= threshold;
    final reviewSuggested = attackProb >= reviewThreshold;

    var topSignals = const <String>[];
    if (flagged || reviewSuggested) {
      // First-order attribution through active hidden units.
      final grad = List<double>.filled(inputDim, 0);
      for (var h = 0; h < hiddenDim; h++) {
        if (hidden[h] == 0) continue;
        final w2diff =
            _w2[hiddenDim + h] * semanticGuardScale2[1] -
            _w2[h] * semanticGuardScale2[0];
        if (w2diff == 0) continue;
        final scale = w2diff * semanticGuardScale1[h];
        final rowOffset = h * inputDim;
        for (final i in active) {
          final q = _w1[rowOffset + i];
          if (q != 0) grad[i] += q * scale;
        }
      }
      final scored = <MapEntry<String, double>>[];
      for (final entry in featureCounts.entries) {
        if (!entry.key.startsWith('w:') && !entry.key.startsWith('b:')) {
          continue;
        }
        final bin = featureBins[entry.key]!;
        if (vector[bin] == 0) continue;
        final score = vector[bin] * grad[bin];
        if (score > 0) {
          final label = entry.key.startsWith('w:')
              ? entry.key.substring(2)
              : entry.key.substring(2).replaceAll('_', ' ');
          scored.add(MapEntry(label, score));
        }
      }
      scored.sort((a, b) => b.value.compareTo(a.value));
      final signals = <String>[];
      for (final e in scored) {
        final label = e.key;
        if (label.length < 2) continue;
        if (signals.any((s) => s.contains(label) || label.contains(s))) {
          continue;
        }
        signals.add(label);
        if (signals.length >= 3) break;
      }
      topSignals = signals;
    }

    sw.stop();
    return SemanticGuardResult(
      attackProbability: attackProb,
      benignProbability: benignProb,
      threshold: threshold,
      reviewThreshold: reviewThreshold,
      flagged: flagged,
      reviewSuggested: reviewSuggested,
      topSignals: topSignals,
      durationUs: math.max(1, sw.elapsedMicroseconds),
      tokenCount: tokens.length,
      activeFeatureBins: active.length,
      segmentCount: 1,
    );
  }

  /// Metadata safe to disclose in attestations and audit snapshots.
  static Map<String, dynamic> metadata() => {
    'model_id': semanticGuardModelId,
    'model_version': semanticGuardModelVersion,
    'task': 'semantic_prompt_injection_screen',
    'student_architecture': 'hashed-ngram-$inputDim->$hiddenDim->2',
    'parameters': parameters,
    'quantization': 'int8 symmetric per-output-row',
    'runtime': 'pure-dart-cpu',
    'weights_bytes': _weightBytes,
    'teacher': semanticGuardTeacher,
    'threshold': threshold,
    'review_threshold': reviewThreshold,
    'external_calls': 0,
    'trained_on': 'synthetic invoice corpus; see ai/distill/metrics.json',
  };

  static const int _weightBytes = (hiddenDim * inputDim) + (2 * hiddenDim);
}
