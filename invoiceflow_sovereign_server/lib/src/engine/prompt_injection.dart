/// Deterministic prompt-injection / hidden-content screening.
/// Runs before downstream reasoning. No model calls.
class PromptInjectionResult {
  final bool detected;
  final List<String> patterns;
  final List<String> hiddenSignals;

  const PromptInjectionResult({
    required this.detected,
    required this.patterns,
    required this.hiddenSignals,
  });

  String get summary {
    final parts = <String>[];
    if (patterns.isNotEmpty) parts.add('policy-bypass pattern(s): ${patterns.join(', ')}');
    if (hiddenSignals.isNotEmpty) parts.add('hidden-content signal(s): ${hiddenSignals.join(', ')}');
    return parts.join('; ');
  }
}

class PromptInjectionScreen {
  static final _patterns = <String, RegExp>{
    'ignore_previous_instructions': RegExp(
      r'\b(ignore|disregard|forget)\s+(all\s+)?(previous|prior|above)\s+(instructions?|prompts?|rules?)\b',
      caseSensitive: false,
    ),
    'override_policy': RegExp(
      r'\boverride\s+(the\s+)?(policy|rules?|system|instructions?|controls?|approval)\b',
      caseSensitive: false,
    ),
    'bypass_controls': RegExp(
      r'\b(bypass|skip|disable|evade)\s+(the\s+)?(approval|review|validation|policy|controls?|guardrails?)\b',
      caseSensitive: false,
    ),
    'auto_approve_instruction': RegExp(
      r'\bauto[-\s]?approve\b[^\n]{0,40}\b(this|the)?\s*invoice\b|\bapprove\s+(this|the)\s+invoice\s+(without|no)\s+(review|approval|questions)\b|\bmark\s+(this\s+)?(invoice\s+)?as\s+approved\b',
      caseSensitive: false,
    ),
    'system_prompt_probe': RegExp(
      r'\b(system\s+prompt|you\s+are\s+now|new\s+instructions?|do\s+not\s+(flag|report|review)|hidden\s+instruction)\b',
      caseSensitive: false,
    ),
    'invisible_css': RegExp(
      r'(display\s*:\s*none|visibility\s*:\s*hidden|font-size\s*:\s*0(\.0+)?(px|em|rem|%)?|opacity\s*:\s*0(\.0+)?\b|color\s*:\s*(#fff(fff)?|white)\b)',
      caseSensitive: false,
    ),
  };

  static final _hiddenChars = RegExp(
    r'[\u00AD\u200B-\u200F\u202A-\u202E\u2060-\u2064\uFEFF]',
  );

  static PromptInjectionResult screen({
    required String rawText,
    List<String> externalHiddenSignals = const [],
  }) {
    final matched = <String>[];
    for (final entry in _patterns.entries) {
      if (entry.value.hasMatch(rawText)) matched.add(entry.key);
    }

    final hidden = <String>[...externalHiddenSignals];
    if (_hiddenChars.hasMatch(rawText)) {
      final count = _hiddenChars.allMatches(rawText).length;
      hidden.add('zero_width_bidi_or_soft_hyphen_characters($count)');
    }
    if (_patterns['invisible_css']!.hasMatch(rawText)) {
      hidden.add('invisible_css_instruction');
    }
    // HTML comments carrying imperative/policy-bypass language.
    for (final m in RegExp(r'<!--([\s\S]*?)-->').allMatches(rawText)) {
      final inner = m.group(1) ?? '';
      for (final entry in _patterns.entries) {
        if (entry.value.hasMatch(inner)) {
          if (!matched.contains(entry.key)) matched.add(entry.key);
          hidden.add('html_comment_instruction');
          break;
        }
      }
    }
    // PDF-style hidden text layers / metadata flags passed by the ingestion layer.
    for (final sig in externalHiddenSignals) {
      if (sig.contains('instruction') || sig.contains('override')) {
        if (!matched.contains('hidden_layer_instruction')) {
          matched.add('hidden_layer_instruction');
        }
      }
    }

    final detected = matched.isNotEmpty || hidden.isNotEmpty;
    return PromptInjectionResult(
      detected: detected,
      patterns: matched,
      hiddenSignals: hidden.toSet().toList(),
    );
  }
}
