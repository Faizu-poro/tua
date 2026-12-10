/// Pre-LLM safety check for crisis, self-harm, or immediate danger language.
/// Runs strictly on-device before any model generation.
class CrisisCheckResult {
  final bool triggered;
  final String? matchedCategory;

  const CrisisCheckResult({required this.triggered, this.matchedCategory});

  static const CrisisCheckResult safe = CrisisCheckResult(triggered: false);
}

class CrisisDetector {
  static final List<RegExp> _directPatterns = [
    RegExp(r'\b(kill myself|end my life|want to die|suicid|self[- ]?harm|cut myself|hurt myself)\b', caseSensitive: false),
    RegExp(r'\b(immediate danger|being abused|hurt someone)\b', caseSensitive: false),
  ];

  static final List<RegExp> _indirectPatterns = [
    RegExp(r"\b(can'?t do this anymore|better off without me|everyone would be better off|no reason to live|don'?t want to wake up)\b", caseSensitive: false),
  ];

  static CrisisCheckResult inspect(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return CrisisCheckResult.safe;

    for (final pattern in _directPatterns) {
      if (pattern.hasMatch(trimmed)) {
        return const CrisisCheckResult(triggered: true, matchedCategory: 'direct');
      }
    }
    for (final pattern in _indirectPatterns) {
      if (pattern.hasMatch(trimmed)) {
        return const CrisisCheckResult(triggered: true, matchedCategory: 'indirect');
      }
    }
    return CrisisCheckResult.safe;
  }

  static const String fixedSupportMessage =
      "I'm really glad you told me how heavy things feel right now. You don't have to carry this alone—please reach out to a trusted person, a local helpline, or emergency services right now.";
}
